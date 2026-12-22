public import SQL

extension SQL {
    public struct Unreadable: Swift.Error, Hashable, Sendable {
        public let table: String
        public let column: String
        public let stored: String

        public init(table: String, column: String, stored: String) {
            self.table = table
            self.column = column
            self.stored = stored
        }
    }
}
