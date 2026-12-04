public import ISO_9075_Foundation

extension SQL {
    public struct Case<Base, QueryValue: _OptionalPromotable> {
        var base: ISO.`9075`.Fragment?

        public init(
            _ base: some SQL.Query.Expression<Base>
        ) {
            self.base = base.queryFragment
        }

        public init() where Base == Bool {}
    }
}

extension SQL.Case {
    public func when(
        _ condition: some SQL.Query.Expression<Base>,
        then expression: some SQL.Query.Expression<QueryValue>
    ) -> SQL.Cases<Base, QueryValue?> {
        SQL.Cases(
            base: base,
            cases: [
                When(predicate: condition.queryFragment, expression: expression.queryFragment)
                    .queryFragment
            ]
        )
    }

    public func when(
        _ condition: some SQL.Query.Expression<Base>,
        then expression: some SQL.Query.Expression<QueryValue._Optionalized>
    ) -> SQL.Cases<Base, QueryValue._Optionalized> {
        SQL.Cases(
            base: base,
            cases: [
                When(predicate: condition.queryFragment, expression: expression.queryFragment)
                    .queryFragment
            ]
        )
    }
}

extension SQL {
    public struct Cases<Base, QueryValue: _OptionalProtocol>: SQL.Query.Expression {
        var base: ISO.`9075`.Fragment?
        var cases: [ISO.`9075`.Fragment]
    }
}

extension SQL.Cases {
    public func when(
        _ condition: some SQL.Query.Expression<Base>,
        then expression: some SQL.Query.Expression<QueryValue>
    ) -> Self {
        var cases = self
        cases.cases.append(
            When(predicate: condition.queryFragment, expression: expression.queryFragment)
                .queryFragment
        )
        return cases
    }

    public func when(
        _ condition: some SQL.Query.Expression<Base>,
        then expression: some SQL.Query.Expression<QueryValue.Wrapped>
    ) -> Self {
        var cases = self
        cases.cases.append(
            When(predicate: condition.queryFragment, expression: expression.queryFragment)
                .queryFragment
        )
        return cases
    }

    public func `else`(
        _ expression: some SQL.Query.Expression<QueryValue.Wrapped>
    ) -> some SQL.Query.Expression<QueryValue.Wrapped> {
        var cases = self
        cases.cases.append("ELSE \(expression)")
        return SQL.Expression(cases.queryFragment)
    }

    public var queryFragment: ISO.`9075`.Fragment {
        var query: ISO.`9075`.Fragment = "CASE"
        if let base {
            query.append(" \(base)")
        }
        query.append(" \(cases.joined(separator: " ")) END")
        return query
    }
}

private struct When: SQL.Query.Expression {
    let predicate: ISO.`9075`.Fragment
    let expression: ISO.`9075`.Fragment
}

extension When {
    typealias QueryValue = Never

    public var queryFragment: ISO.`9075`.Fragment {
        "WHEN \(predicate) THEN \(expression)"
    }
}
