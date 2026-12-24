public import ISO_9075_2

extension SQL.Query {
    public struct Binding<QueryValue: SQL.Query.Representable & SQL.Query.Expression>: SQL.Query.Expression {
        public let base: QueryValue

        public init(
            _ output: QueryValue.QueryOutput,
            as queryValueType: QueryValue.Type = QueryValue.self
        ) {
            self.base = QueryValue(output: output)
        }
    }
}

extension SQL.Query.Binding {
    public var fragment: ISO.`9075`.`2`.Fragment {
        base.fragment
    }
}

extension SQL.Query.Binding: Swift.Sendable where QueryValue: Swift.Sendable {}
extension SQL.Query.Binding: Swift.Equatable where QueryValue: Swift.Equatable {}
extension SQL.Query.Binding: Swift.Hashable where QueryValue: Swift.Hashable {}
