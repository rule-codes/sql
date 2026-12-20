import Byte
public import ISO_9075_Call_Level_Interface
import NIST_FIPS_180_4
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

extension SQL.Migration where Connection: ~Copyable & ~Escapable {
    public func lock(_ text: String) -> String {
        "\(name) \(NIST.FIPS.`180`.`4`.SHA256.digest([Byte](utf8: text)).hex)"
    }
}
