import ISO_9075_Foundation

extension SQL.Collations {
    public struct Named: SQL.Collation, Sendable {
        public let name: String

        public init(_ name: String) {
            self.name = name
        }

        public init(_ collation: some SQL.Collation) {
            self.name = collation.name
        }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Collations.Named")
    public typealias NamedCollation = SQL.Collations.Named
}
