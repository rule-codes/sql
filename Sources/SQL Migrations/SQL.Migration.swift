public import ISO_9075_Call_Level_Interface
public import SQL

extension SQL {
    public struct Migration<Connection: ISO.`9075`.Connection & ~Copyable & ~Escapable>: Sendable {
        public let name: String
        public let up: @Sendable (borrowing Connection) throws(ISO.`9075`.Error) -> Void

        public init(
            name: String,
            up: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.Error) -> Void
        ) {
            self.name = name
            self.up = up
        }
    }
}
