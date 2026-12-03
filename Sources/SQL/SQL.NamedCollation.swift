public import ISO_9075_Foundation

extension SQL {
    public struct NamedCollation: SQL.Collation, Sendable {
        public let name: String

        public init(_ name: String) {
            self.name = name
        }

        public init(_ collation: some SQL.Collation) {
            self.name = collation.name
        }
    }
}
