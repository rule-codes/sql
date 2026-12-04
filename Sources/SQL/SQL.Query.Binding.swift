public import ISO_9075_Foundation

extension SQL.Query {
    public struct Binding<QueryValue: SQL.Query.Representable & SQL.Query.Expression>: SQL.Query.Expression {
        public let base: QueryValue

        public init(
            _ queryOutput: QueryValue.QueryOutput,
            as queryValueType: QueryValue.Type = QueryValue.self
        ) {
            self.base = QueryValue(queryOutput: queryOutput)
        }
    }
}

extension SQL.Query.Binding {
    public var queryFragment: ISO.`9075`.Fragment {
        base.queryFragment
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Binding")
    public typealias BindQueryExpression<QueryValue: SQL.Query.Representable & SQL.Query.Expression> = SQL.Query.Binding<QueryValue>
}
