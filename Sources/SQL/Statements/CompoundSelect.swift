public import ISO_9075

extension SQL.Query.Partial {
    public func union(
        _ other: some SQL.Query.Partial<QueryValue>
    ) -> some SQL.Query.Partial<QueryValue> {
        union(.distinct, other)
    }

    public func union(
        _ quantifier: SQL.Quantifier,
        _ other: some SQL.Query.Partial<QueryValue>
    ) -> some SQL.Query.Partial<QueryValue> {
        CompoundSelect(lhs: self, operator: quantifier == .all ? .unionAll : .union, rhs: other)
    }

    public func intersect<F, J>(
        _ other: some SQL.Query.Select<QueryValue, F, J>
    ) -> some SQL.Query.Partial<QueryValue> {
        CompoundSelect(lhs: self, operator: .intersect, rhs: other)
    }

    public func except<F, J>(
        _ other: some SQL.Query.Select<QueryValue, F, J>
    ) -> some SQL.Query.Partial<QueryValue> {
        CompoundSelect(lhs: self, operator: .except, rhs: other)
    }
}

private struct CompoundSelect<QueryValue>: SQL.Query.Partial {

    let lhs: ISO.`9075`.Fragment
    let `operator`: ISO.`9075`.Fragment
    let rhs: ISO.`9075`.Fragment
    let hasUpsertParsingAmbiguity: Bool

    init(lhs: some SQL.Query.Partial, operator: Operator, rhs: some SQL.Query.Partial) {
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
        let isUnion = `operator` != Operator.intersect.queryFragment && `operator` != Operator.except.queryFragment
        guard !lhs.isEmpty else { return isUnion ? rhs : "" }
        guard !rhs.isEmpty else { return `operator` == Operator.intersect.queryFragment ? "" : lhs }
        return "\(lhs)\(.newline)\(`operator`.indented())\(.newline)\(rhs)"
    }
}

extension CompoundSelect {
    struct Operator {
        let queryFragment: ISO.`9075`.Fragment
    }
}

extension CompoundSelect.Operator {
    fileprivate static var except: Self { Self(queryFragment: "EXCEPT") }
    fileprivate static var intersect: Self { Self(queryFragment: "INTERSECT") }
    fileprivate static var union: Self { Self(queryFragment: "UNION") }
    fileprivate static var unionAll: Self { Self(queryFragment: "UNION ALL") }
}
