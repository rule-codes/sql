internal import Cardinal
public import ISO_9075_2

extension SQL {
    public struct Held<QueryValue, From: SQL.Table>: Sendable {
        let clauses: _SelectClauses
    }
}

extension SQL.Held: SQL.Statement {
    public var query: ISO.`9075`.`2`.Fragment {
        guard !clauses.isEmpty else { return "" }
        return "\(SQL.Select<QueryValue, From, ()>(clauses: clauses).query)\(clauses.hold)"
    }
}

extension SQL.Held: SQL.Bounded {
    func limited(to bound: Cardinal) -> ISO.`9075`.`2`.Fragment {
        guard !clauses.isEmpty else { return "" }
        return "\(SQL.Select<QueryValue, From, ()>(clauses: clauses).limited(to: bound))\(clauses.hold)"
    }
}

extension _SelectClauses {
    fileprivate var hold: ISO.`9075`.`2`.Fragment {
        guard !distinct, group.isEmpty, having.isEmpty, window.isEmpty else {
            return "\(ISO.`9075`.`2`.Value.invalid(ISO.`9075`.`2`.Value.Failure("a select that merges rows holds none of them")))"
        }
        return "\(ISO.`9075`.`2`.Keyword.hold)"
    }
}

extension SQL.Query.Select where Joins == () {
    @_disfavoredOverload
    public func held() -> SQL.Held<QueryValue, From> {
        SQL.Held(clauses: _selectClauses)
    }

    public func held() -> SQL.Held<From, From> where QueryValue == () {
        SQL.Held(clauses: _selectClauses)
    }
}
