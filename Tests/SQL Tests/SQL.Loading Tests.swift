import Cardinal
import ISO_9075_3
import SQL
import SQL_Macros
import SQL_Test_Support
import Testing

@Suite struct `SQL.Loading Tests` {
    struct Check: Equatable, Sendable {
        let name: String
        let findings: [Finding]
    }
    struct Finding: Equatable, Sendable {
        let rule: String
        let sites: [Site.Record]
    }
    enum Site {}

    static var finding: some SQL.Loading<Finding.Record, Finding> {
        SQL.Loaded(
            Finding.init(rule:sites:),
            SQL.Own(\Finding.Record.rule),
            SQL.Related(Site.Record.all.select(), by: { $0.finding }, of: { (row: Finding.Record.Definition) in row.id })
        )
    }

    static func check(maximum: Cardinal? = nil) -> some SQL.Loading<Check.Record, Check> {
        SQL.Loaded(
            Check.init(name:findings:),
            SQL.Own(\Check.Record.name),
            SQL.Related(finding, by: { $0.check }, of: { (row: Check.Record.Definition) in row.id }, maximum: maximum)
        )
    }

    static func scripted() -> SQL.Recording {
        let recording = SQL.Recording()
        recording.script([
            .init(["id": .int(1), "name": .text("one"), "id 2": .int(1)]),
            .init(["id": .int(2), "name": .text("two"), "id 2": .int(2)]),
        ])
        recording.script([
            .init(["id": .int(10), "check": .int(2), "rule": .text("x")]),
            .init(["id": .int(11), "check": .int(1), "rule": .text("y")]),
            .init(["id": .int(12), "check": .int(2), "rule": .text("z")]),
        ])
        recording.script([.init(["id": .int(100), "finding": .int(12)])])
        return recording
    }

    @Test func `each level is one statement, and each child stands with its parent`() async throws {
        let recording = Self.scripted()
        let checks = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try Check.Record.all.order { $0.id }.fetch.all(connection, as: Self.check())
        }
        #expect(
            checks == [
                Check(name: "one", findings: [.init(rule: "y", sites: [])]),
                Check(name: "two", findings: [.init(rule: "x", sites: []), .init(rule: "z", sites: [.init(id: 100, finding: 12)])]),
            ]
        )
        #expect(recording.executed.count == 3)
    }

    @Test func `one row comes with its children, by one statement of one row`() async throws {
        let recording = Self.scripted()
        let check = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try Check.Record.all.fetch.one(connection, as: Self.check())
        }
        #expect(check == Check(name: "one", findings: [.init(rule: "y", sites: [])]))
        #expect(
            recording.executed.first?.sql == """
                SELECT "checks"."id", "checks"."name"
                FROM "checks"
                LIMIT $1
                """
        )
    }

    @Test func `no row asks for no children`() async throws {
        let recording = SQL.Recording()
        recording.script([])
        let checks = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try Check.Record.all.fetch.all(connection, as: Self.check())
        }
        #expect(checks == [])
        #expect(recording.executed.count == 1)
    }

    @Test func `a page loads the children of the rows it shows`() async throws {
        let recording = Self.scripted()
        let page = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try Check.Record.all.fetch.page(connection, after: nil, limit: 1, as: Self.check()).page
        }
        #expect(page == SQL.Page(rows: [Check(name: "one", findings: [.init(rule: "y", sites: [])])], more: true))
    }

    @Test func `more children than the bound is an error`() async throws {
        let recording = Self.scripted()
        await #expect(throws: ISO.`9075`.`3`.Error.self) {
            try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
                try Check.Record.all.fetch.all(connection, as: Self.check(maximum: 1))
            }
        }
    }
}

extension `SQL.Loading Tests`.Check {
    @Table("checks") struct Record: Equatable, Sendable {
        let id: Int
        let name: String
    }
}

extension `SQL.Loading Tests`.Finding {
    @Table("findings") struct Record: Equatable, Sendable {
        let id: Int
        let check: Int
        let rule: String
    }
}

extension `SQL.Loading Tests`.Site {
    @Table("sites") struct Record: Equatable, Sendable {
        let id: Int
        let finding: Int
    }
}

extension `SQL.Loading Tests` {
    @Test func `as many children as the bound are loaded`() async throws {
        let recording = Self.scripted()
        let checks = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try Check.Record.all.fetch.all(connection, as: Self.check(maximum: 3))
        }
        #expect(checks.map(\.findings.count) == [1, 2])
    }
}

extension `SQL.Loading Tests` {
    struct Short: SQL.Loading {
        func values(
            of records: [Site.Record],
            from query: SQL.SelectOf<Site.Record>,
            _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
        ) throws(ISO.`9075`.`3`.Error) -> [Int] { Array(records.map(\.id).dropLast()) }
    }

    @Test func `a part that answers fewer values than there are rows is an error`() async throws {
        let recording = SQL.Recording()
        recording.script([1, 2].map { SQL.Row(["id": .int($0), "finding": .int(1)]) })
        await #expect(throws: ISO.`9075`.`3`.Error.decoding("1 values for 2 rows of sites")) {
            try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
                try Site.Record.all.fetch.all(connection, as: SQL.Loaded({ $0 }, Short())).count
            }
        }
    }
}
