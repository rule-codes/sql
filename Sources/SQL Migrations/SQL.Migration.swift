import Byte
public import ISO_9075_3
import NIST_FIPS_180
public import SQL

extension SQL {
    public struct Migration<Connection: ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable>: Sendable {
        public let name: String
        public let up: @Sendable (borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Void

        public init(
            name: String,
            up: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Void
        ) {
            self.name = name
            self.up = up
        }
    }
}

extension SQL.Migration where Connection: ~Copyable & ~Escapable {
    public init(name: String, statements: [SQL.Expression<Void>]) {
        self.init(name: name) { (connection: borrowing Connection) throws(ISO.`9075`.`3`.Error) in
            for statement in statements {
                _ = try connection.execute(statement.query)
            }
        }
    }

    public func lock(_ text: String) -> String {
        "\(name) \(NIST.FIPS.`180`.SHA256.digest([Byte](utf8: text)).hex)"
    }
}
