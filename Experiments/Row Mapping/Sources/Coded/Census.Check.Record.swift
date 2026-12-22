public import Checks
public import Coder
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

extension Census.Check {
    public struct Coder: Coding {
        public typealias Failure = SQL::SQL.Unreadable

        typealias Field = SQL::SQL.Mapping<Record, Census.Check>.Field

        public init() {}

        @Coder::Coder.Builder<Record, Record?>
        public var body:
            some Coding & Parsing<Record, Census.Check, Failure>
                & Serializing<Census.Check, Record?, Failure>
        {
            SQL::SQL.Mapping(Record.init, Census.Check.init) {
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
}

extension Census.Check {
    public init(_ record: Record) throws(SQL::SQL.Unreadable) {
        var record = record
        self = try Coder().parse(&record)
    }
}

extension Census.Check.Record {
    public init(_ check: Census.Check) throws(SQL::SQL.Unreadable) {
        var record: Self?
        try Census.Check.Coder().serialize(check, into: &record)
        guard let record else { throw .init(\Self.repository, "nothing") }
        self = record
    }
}
