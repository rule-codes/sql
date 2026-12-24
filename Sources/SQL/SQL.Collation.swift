public import ISO_9075_2

extension SQL {
    public protocol Collation: SQL.Query.Expression<Never> {
        var name: String { get }
    }
}

extension SQL.Collation {
    public var fragment: ISO.`9075`.`2`.Fragment {
        "\(quote: name)"
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable<String?> {
    public func collate(_ collation: some SQL.Collation) -> some SQL.Query.Expression<QueryValue> {
        SQL.Expression("\(self) COLLATE \(collation)")
    }
}
