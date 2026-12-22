public import Checks
public import SQL
import SQL_Macros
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

        public init(_ check: Census.Check) {
            repository = check.repository.underlying.lowercased()
            head = check.head.rawValue
            kind = check.kind.rawValue
            state = check.state.rawValue
            since = check.since
            detail = check.detail
            run = check.run
            at = check.at
        }
    }
}

extension Census.Check {
    public init?(_ record: Record) {
        guard
            let head = Git.Commit(rawValue: record.head),
            let kind = Kind(rawValue: record.kind),
            let state = State(rawValue: record.state)
        else { return nil }
        self.init(
            repository: .init(record.repository),
            head: head,
            kind: kind,
            state: state,
            since: record.since,
            detail: record.detail,
            run: record.run,
            at: record.at
        )
    }
}
