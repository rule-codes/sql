public import Checks
import Optic
public import SQL
import SQL_Macros
public import SQL_Mapping
import SQL_Mapping_Macros
public import Time

extension Census.Check {
    @Table("checks")
    @Mapped(Census.Check.self)
    public struct Record: SQL::SQL.Table, SQL::SQL.Mapped, Equatable, Sendable {
        @Convert(Census.Repository.ID.lowercased) public let repository: String
        public let head: String
        public let kind: String
        public let state: String
        public let since: Time.Instant
        public let detail: String
        public let run: String
        public let at: Time.Instant
    }
}
