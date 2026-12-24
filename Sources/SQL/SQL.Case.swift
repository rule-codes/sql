public import ISO_9075_2

extension SQL {
    public struct Case<Base, QueryValue: _OptionalPromotable> {
        var base: ISO.`9075`.`2`.Fragment?

        public init(
            _ base: some SQL.Query.Expression<Base>
        ) {
            self.base = base.fragment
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
                When(predicate: condition.fragment, expression: expression.fragment)
                    .fragment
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
                When(predicate: condition.fragment, expression: expression.fragment)
                    .fragment
            ]
        )
    }
}

extension SQL.Case: Swift.Sendable where Base: Swift.Sendable, QueryValue: Swift.Sendable {}
extension SQL.Case: Swift.Equatable where Base: Swift.Equatable, QueryValue: Swift.Equatable {}
extension SQL.Case: Swift.Hashable where Base: Swift.Hashable, QueryValue: Swift.Hashable {}
