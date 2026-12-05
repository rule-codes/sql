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
