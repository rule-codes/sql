public import Checks
public import SQL
import SQL_Macros
public import SQL_Mapping
public import Time

extension Census.Check {
    @Table("checks")
    public struct Record: SQL::SQL.Table, Equatable, Sendable {
        public let repository: String
        public let head: String
        public let kind: String
        public let state: String
        public let since: Time.Instant
        public let detail: String
        public let run: String
        public let at: Time.Instant
    }
}

extension Census.Check.Record: SQL::SQL.Mapped {
    public static var body: SQL::SQL.Mapping<Self, Census.Check> {
        SQL::SQL.Mapping(Self.init, Census.Check.init) {
            Field(\.repository, \.repository, Census.Repository.ID.lowercased)
            Field(\.head, \.head)
            Field(\.kind, \.kind)
            Field(\.state, \.state)
            Field(\.since, \.since)
            Field(\.detail, \.detail)
            Field(\.run, \.run)
            Field(\.at, \.at)
        }
    }
}
