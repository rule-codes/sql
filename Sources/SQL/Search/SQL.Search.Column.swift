public import ISO_9075_2

extension SQL.Search {
    public struct Column: Sendable, Hashable {
        public let table: String

        public let name: String

        public init<On: SQL.Table>(_ column: KeyPath<On.Definition, SQL.Columns.Stored<On, String>>) {
            self.table = On.primary.name
            self.name = On.columns[keyPath: column].name
        }
    }
}

extension SQL.Search.Column {
    public var reference: ISO.`9075`.`2`.Fragment {
        "\(quote: table).\(quote: name)"
    }
}
