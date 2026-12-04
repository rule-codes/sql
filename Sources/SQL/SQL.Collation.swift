public import ISO_9075_Foundation

extension SQL {
    public protocol Collation: SQL.Query.Expression<Never> {
        var name: String { get }
    }
}

extension SQL.Collation {
    public var queryFragment: ISO.`9075`.Fragment {
        "\(quote: name)"
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable<String?> {
    public func collate(_ collation: some SQL.Collation) -> some SQL.Query.Expression<QueryValue> {
        SQL.Expression("\(self) COLLATE \(collation)")
    }
}
