public import Checks
public import Coder
import Map
import Pair
public import SQL
public import SQL_Coding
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

        public init() {}

        @Coder::Coder.Builder<Record, SQL::SQL.Partial<Record>>
        public var body:
            some Coding & Parsing<Record, Census.Check, Failure>
                & Serializing<Census.Check, SQL::SQL.Partial<Record>, Failure>
        {
            SQL::SQL.Group {
                SQL::SQL.Cell(\Record.repository, Census.Repository.ID.lowercased)
                SQL::SQL.Cell(\Record.head, as: Git.Commit.self)
                SQL::SQL.Cell(\Record.kind, as: Kind.self)
                SQL::SQL.Cell(\Record.state, as: State.self)
                SQL::SQL.Cell(\Record.since)
                SQL::SQL.Cell(\Record.detail)
                SQL::SQL.Cell(\Record.run)
                SQL::SQL.Cell(\Record.at)
            }
            .map(
                to: { row in
                    Census.Check(
                        repository: row.first.first.first.first.first.first.first,
                        head: row.first.first.first.first.first.first.second,
                        kind: row.first.first.first.first.first.second,
                        state: row.first.first.first.first.second,
                        since: row.first.first.first.second,
                        detail: row.first.first.second,
                        run: row.first.second,
                        at: row.second
                    )
                },
                from: { check in
                    Pair(Pair(Pair(Pair(Pair(Pair(Pair(check.repository, check.head), check.kind), check.state), check.since), check.detail), check.run), check.at)
                }
            )
        }
    }
}

extension Census.Check.Record {
    public init(_ partial: SQL::SQL.Partial<Self>) throws(SQL::SQL.Unreadable) {
        self.init(
            repository: try partial[\.repository],
            head: try partial[\.head],
            kind: try partial[\.kind],
            state: try partial[\.state],
            since: try partial[\.since],
            detail: try partial[\.detail],
            run: try partial[\.run],
            at: try partial[\.at]
        )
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
        var partial = SQL::SQL.Partial<Self>()
        try Census.Check.Coder().serialize(check, into: &partial)
        try self.init(partial)
    }
}
