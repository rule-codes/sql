public import ISO_9075_2

extension SQL {
    public struct Cases<Base, QueryValue: _OptionalProtocol>: SQL.Query.Expression {
        var base: ISO.`9075`.`2`.Fragment?
        var cases: [ISO.`9075`.`2`.Fragment]
    }
}

extension SQL.Cases {
    public func when(
        _ condition: some SQL.Query.Expression<Base>,
        then expression: some SQL.Query.Expression<QueryValue>
    ) -> Self {
        var cases = self
        cases.cases.append(
            When(predicate: condition.fragment, expression: expression.fragment)
                .fragment
        )
        return cases
    }

    public func when(
        _ condition: some SQL.Query.Expression<Base>,
        then expression: some SQL.Query.Expression<QueryValue.Wrapped>
    ) -> Self {
        var cases = self
        cases.cases.append(
            When(predicate: condition.fragment, expression: expression.fragment)
                .fragment
        )
        return cases
    }

    public func `else`(
        _ expression: some SQL.Query.Expression<QueryValue.Wrapped>
    ) -> some SQL.Query.Expression<QueryValue.Wrapped> {
        var cases = self
        cases.cases.append("ELSE \(expression)")
        return SQL.Expression(cases.fragment)
    }

    public var fragment: ISO.`9075`.`2`.Fragment {
        var query: ISO.`9075`.`2`.Fragment = "CASE"
        if let base {
            query.append(" \(base)")
        }
        query.append(" \(cases.joined(separator: " ")) END")
        return query
    }
}

extension SQL.Cases: Swift.Sendable where Base: Swift.Sendable, QueryValue: Swift.Sendable {}
extension SQL.Cases: Swift.Equatable where Base: Swift.Equatable, QueryValue: Swift.Equatable {}
extension SQL.Cases: Swift.Hashable where Base: Swift.Hashable, QueryValue: Swift.Hashable {}
