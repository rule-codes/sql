public import ISO_9075_Foundation

extension SQL {
    public struct SQLQueryExpression<QueryValue>: Sendable, SQL.Statement {
        public let queryFragment: ISO.`9075`.Fragment

        public init(
            _ queryFragment: ISO.`9075`.Fragment,
            as queryValueType: QueryValue.Type = QueryValue.self
        ) {
            self.queryFragment = queryFragment
        }

        public init(_ queryFragment: ISO.`9075`.Fragment) where QueryValue == () {
            self.queryFragment = queryFragment
        }

        @_disfavoredOverload
        public init(_ expression: some SQL.QueryExpression<QueryValue>) {
            self.queryFragment = expression.queryFragment
        }

        public init(_ statement: some SQL.Statement<QueryValue>) {
            self.queryFragment = statement.query
        }
    }
}

extension SQL.SQLQueryExpression {
    public typealias From = Never

    public var query: ISO.`9075`.Fragment { queryFragment }
}
