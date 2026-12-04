public import ISO_9075_Foundation

extension SQL.PartialSelectStatement {
    public func union(
        all: Bool = false,
        _ other: some SQL.PartialSelectStatement<QueryValue>
    ) -> some SQL.PartialSelectStatement<QueryValue> {
        CompoundSelect(lhs: self, operator: all ? .unionAll : .union, rhs: other)
    }

    public func intersect<F, J>(
        _ other: some SQL.SelectStatement<QueryValue, F, J>
    ) -> some SQL.PartialSelectStatement<QueryValue> {
        CompoundSelect(lhs: self, operator: .intersect, rhs: other)
    }

    public func except<F, J>(
        _ other: some SQL.SelectStatement<QueryValue, F, J>
    ) -> some SQL.PartialSelectStatement<QueryValue> {
        CompoundSelect(lhs: self, operator: .except, rhs: other)
    }
}

private struct CompoundSelect<QueryValue>: SQL.PartialSelectStatement {

    let lhs: ISO.`9075`.Fragment
    let `operator`: ISO.`9075`.Fragment
    let rhs: ISO.`9075`.Fragment
    let hasUpsertParsingAmbiguity: Bool

    init(lhs: some SQL.PartialSelectStatement, operator: Operator, rhs: some SQL.PartialSelectStatement) {
        self.lhs = lhs.query
        self.operator = `operator`.queryFragment
        self.rhs = rhs.query
        hasUpsertParsingAmbiguity =
            self.rhs.isEmpty ? lhs._hasUpsertParsingAmbiguity : rhs._hasUpsertParsingAmbiguity
    }
}

extension CompoundSelect {
    var _hasUpsertParsingAmbiguity: Bool { hasUpsertParsingAmbiguity }
}

extension CompoundSelect {
    typealias From = Never
    typealias Joins = Never

    var query: ISO.`9075`.Fragment {
        guard !lhs.isEmpty else { return rhs }
        guard !rhs.isEmpty else { return lhs }
        return "\(lhs)\(.newlineOrSpace)\(`operator`.indented())\(.newlineOrSpace)\(rhs)"
    }
}

extension CompoundSelect {
    struct Operator {
        let queryFragment: ISO.`9075`.Fragment
    }
}

extension CompoundSelect.Operator {
    static var except: Self { Self(queryFragment: "EXCEPT") }
    static var intersect: Self { Self(queryFragment: "INTERSECT") }
    static var union: Self { Self(queryFragment: "UNION") }
    static var unionAll: Self { Self(queryFragment: "UNION ALL") }
}
