public import ISO_9075_Foundation

extension SQL.Query {
    public struct Coalesce<QueryValue>: SQL.Query.Expression {
        private let arguments: [ISO.`9075`.Fragment]

        init(_ arguments: [ISO.`9075`.Fragment]) {
            self.arguments = arguments
        }
    }
}

extension SQL.Query.Coalesce {
    public var queryFragment: ISO.`9075`.Fragment {
        "coalesce(\(arguments.joined(separator: ", ")))"
    }

    public static func ?? <T: _OptionalProtocol<QueryValue>>(
        lhs: some SQL.Query.Expression<T>,
        rhs: Self
    ) -> SQL.Query.Coalesce<QueryValue> {
        Self([lhs.queryFragment] + rhs.arguments)
    }
}

extension SQL.Query.Coalesce where QueryValue: _OptionalProtocol {
    public static func ?? (
        lhs: some SQL.Query.Expression<QueryValue>,
        rhs: Self
    ) -> Self {
        Self([lhs.queryFragment] + rhs.arguments)
    }
}
