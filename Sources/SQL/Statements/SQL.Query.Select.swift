public import Cardinal
public import ISO_9075_2

extension SQL.Query {
    public protocol Select<QueryValue, From, Joins>: SQL.Query.Partial
    where From: SQL.Table {
        func select() -> SQL.Select<QueryValue, From, Joins>

        var _selectClauses: _SelectClauses { get }
    }
}

extension SQL.Query.Select {
    public func select() -> SQL.Select<QueryValue, From, Joins> {
        SQL.Select(clauses: _selectClauses)
    }

    public func star<each J: SQL.Table>() -> SQL.Select<(From, repeat each J), From, Joins>
    where Joins == (repeat each J) {
        let select = select()
        var clauses = select.clauses
        clauses.columns = select.selectedColumns
        return SQL.Select(clauses: clauses)
    }
}

extension SQL {
    public typealias SelectStatementOf<From: SQL.Table, each Join: SQL.Table> =
        SQL.Query.Select<(), From, (repeat each Join)>
}

extension SQL.Query.Select {
    public static func `where`<From>(
        _ predicate: (From.Definition) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> Self
    where Self == SQL.Where<From> {
        Self(predicates: [predicate(From.columns).fragment])
    }
}

extension SQL.Query.Select {
    public var _hasUpsertParsingAmbiguity: Bool {
        _selectClauses.hasUpsertParsingAmbiguity
    }
}

extension SQL.Select {
    public var _hasUpsertParsingAmbiguity: Bool {
        _rendersFromClause && clauses.hasUpsertParsingAmbiguity
    }
}

extension _SelectClauses {
    var hasUpsertParsingAmbiguity: Bool {
        !isEmpty
            && joins.isEmpty
            && `where`.isEmpty
            && group.isEmpty
            && having.isEmpty
            && order.isEmpty
            && limit == nil
    }
}

extension SQL.Query.Select {
    public func query(maximum bound: Cardinal) -> ISO.`9075`.`2`.Fragment {
        select().limited(to: bound)
    }
}

extension SQL.Select {
    public func query(maximum bound: Cardinal) -> ISO.`9075`.`2`.Fragment {
        From._fromTable == nil ? query : limited(to: bound)
    }

    func limited(to bound: Cardinal) -> ISO.`9075`.`2`.Fragment {
        var select = self
        guard select.clauses.limit?.maxLength == nil, bound < Cardinal(UInt.max) else { return select.query }
        select.clauses.limit = _LimitClause(maxLength: "\(raw: bound.add.saturating(.one).description)", offset: select.clauses.limit?.offset)
        return select.query
    }
}
