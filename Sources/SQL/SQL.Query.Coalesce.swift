public import ISO_9075_2

extension SQL.Query {
    public struct Coalesce<QueryValue>: SQL.Query.Expression {
        private let arguments: [ISO.`9075`.`2`.Fragment]

        init(_ arguments: [ISO.`9075`.`2`.Fragment]) {
            self.arguments = arguments
        }
    }
}

extension SQL.Query.Coalesce {
    public var fragment: ISO.`9075`.`2`.Fragment {
        "coalesce(\(arguments.joined(separator: ", ")))"
    }

    public static func ?? <T: _OptionalProtocol<QueryValue>>(
        lhs: some SQL.Query.Expression<T>,
        rhs: Self
    ) -> SQL.Query.Coalesce<QueryValue> {
        Self([lhs.fragment] + rhs.arguments)
    }
}

extension SQL.Query.Coalesce where QueryValue: _OptionalProtocol {
    public static func ?? (
        lhs: some SQL.Query.Expression<QueryValue>,
        rhs: Self
    ) -> Self {
        Self([lhs.fragment] + rhs.arguments)
    }
}

extension SQL.Query.Coalesce: Swift.Sendable where QueryValue: Swift.Sendable {}
extension SQL.Query.Coalesce: Swift.Equatable where QueryValue: Swift.Equatable {}
extension SQL.Query.Coalesce: Swift.Hashable where QueryValue: Swift.Hashable {}
