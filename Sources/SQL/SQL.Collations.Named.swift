import ISO_9075_2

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

extension SQL.Collations.Named: Swift.Equatable {}
extension SQL.Collations.Named: Swift.Hashable {}
