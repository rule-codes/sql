extension SQL {
    public protocol PartialSelectStatement<QueryValue>: SQL.Statement {}
}

extension SQL {
    public protocol SelectStatement<QueryValue, From, Joins>: SQL.PartialSelectStatement
    where From: SQL.Table {
        func asSelect() -> SQL.Select<QueryValue, From, Joins>

        var _selectClauses: _SelectClauses { get }
    }
}

extension SQL.SelectStatement {
    public func asSelect() -> SQL.Select<QueryValue, From, Joins> {
        SQL.Select(clauses: _selectClauses)
    }

    public var _selectClauses: _SelectClauses {
        asSelect().clauses
    }

    public func selectStar<each J: SQL.Table>() -> SQL.Select<(From, repeat each J), From, Joins>
    where Joins == (repeat each J) {
        var select = SQL.Select<(From, repeat each J), From, Joins>()
        select.clauses = asSelect().clauses
        return select
    }
}

extension SQL {
    public typealias SelectStatementOf<From: SQL.Table, each Join: SQL.Table> =
        SQL.SelectStatement<(), From, (repeat each Join)>
}

extension SQL.SelectStatement {
    public static func `where`<From>(
        _ predicate: (From.TableColumns) -> some SQL.QueryExpression<some _OptionalPromotable<Bool?>>
    ) -> Self
    where Self == SQL.Where<From> {
        Self(predicates: [predicate(From.columns).queryFragment])
    }
}

extension SQL.SelectStatement {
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
