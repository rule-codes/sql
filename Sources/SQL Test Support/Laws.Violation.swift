import ISO_9075_Call_Level_Interface
import SQL
import SQL_Macros

extension Laws {
    public struct Violation: Hashable, Sendable, CustomStringConvertible {
        public let law: String
        public let expected: String
        public let actual: String

        public init(law: String, expected: String, actual: String) {
            self.law = law
            self.expected = expected
            self.actual = actual
        }
    }
}

extension Laws.Violation {
    public var description: String { "\(law): expected \(expected), found \(actual)" }
}
