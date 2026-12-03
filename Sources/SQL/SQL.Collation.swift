public import ISO_9075_Foundation

extension SQL {
    public protocol Collation: SQL.QueryExpression<Never> {
        var name: String { get }
    }
}

extension SQL.Collation {
    public var queryFragment: ISO.`9075`.Fragment {
        "\(quote: name)"
    }
}

extension SQL.QueryExpression where QueryValue: _OptionalPromotable<String?> {
    public func collate(_ collation: some SQL.Collation) -> some SQL.QueryExpression<QueryValue> {
        SQL.SQLQueryExpression("\(self) COLLATE \(collation)")
    }
}
