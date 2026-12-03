public import ISO_9075_Foundation

extension SQL {
    public struct BindQueryExpression<QueryValue: SQL.QueryRepresentable & SQL.QueryExpression>: SQL.QueryExpression {
        public let base: QueryValue

        public init(
            _ queryOutput: QueryValue.QueryOutput,
            as queryValueType: QueryValue.Type = QueryValue.self
        ) {
            self.base = QueryValue(queryOutput: queryOutput)
        }
    }
}

extension SQL.BindQueryExpression {
    public var queryFragment: ISO.`9075`.Fragment {
        base.queryFragment
    }
}
