public import ISO_9075_2

extension SQL {
    public struct Expression<QueryValue>: Sendable, SQL.Statement {
        public let fragment: ISO.`9075`.`2`.Fragment

        public init(
            _ fragment: ISO.`9075`.`2`.Fragment,
            as queryValueType: QueryValue.Type = QueryValue.self
        ) {
            self.fragment = fragment
        }

        public init(_ fragment: ISO.`9075`.`2`.Fragment) where QueryValue == () {
            self.fragment = fragment
        }

        @_disfavoredOverload
        public init(_ expression: some SQL.Query.Expression<QueryValue>) {
            self.fragment = expression.fragment
        }

        public init(_ statement: some SQL.Statement<QueryValue>) {
            self.fragment = statement.query
        }
    }
}

extension SQL.Expression {
    public typealias From = Never

    public var query: ISO.`9075`.`2`.Fragment { fragment }
}

extension SQL.Expression: Swift.Equatable where QueryValue: Swift.Equatable {}
extension SQL.Expression: Swift.Hashable where QueryValue: Swift.Hashable {}
