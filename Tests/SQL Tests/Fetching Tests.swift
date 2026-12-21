import Cardinal
import ISO_9075_Call_Level_Interface
import SQL
import SQL_Macros
import SQL_Test_Support
import Testing

@Suite(.timeLimit(.minutes(1))) struct `Fetching Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}

    @Table("fetching_samples")
    struct Sample: Equatable {
        let id: Int
    }

    struct Numbered: ISO.`9075`.Dialect {
        func placeholder(_ position: Ordinal) -> String { "$\(position)" }
    }

    final class Tally {
        var decodes = 0
    }

    struct Tallied: ISO.`9075`.Connection {
        let dialect = Numbered()
        let tally: Tally
        let rows = (1...4).map { SQL.Row(["id": .int($0), "other": .int($0)]) }

        func execute(_ statement: ISO.`9075`.Rendering) throws(ISO.`9075`.Error) -> Cardinal { 0 }

        func fetchAll<Value>(
            _ statement: ISO.`9075`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.Error) -> Value
        ) throws(ISO.`9075`.Error) -> [Value] {
            try rows.map { row throws(ISO.`9075`.Error) in
                tally.decodes += 1
                return try decode(row)
            }
        }

        func fetchOne<Value>(
            _ statement: ISO.`9075`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.Error) -> Value
        ) throws(ISO.`9075`.Error) -> Value? {
            try rows.first.map { row throws(ISO.`9075`.Error) in
                tally.decodes += 1
                return try decode(row)
            }
        }
    }
}

extension `Fetching Tests`.Unit {
    @Test func `a table's count is the cardinal its engine reports`() async throws {
        let database = SQL.Recording()
        database.script([SQL.Row(["count": .int(3)])])
        let count = try await database.read { connection throws(ISO.`9075`.Error) in
            try `Fetching Tests`.Sample.fetch.count(connection)
        }
        #expect(count == 3)
    }
}

extension `Fetching Tests`.Unit {
    @Test func `fetching one of many rows decodes one row, in every form of one`() throws {
        typealias Sample = `Fetching Tests`.Sample
        let tally = `Fetching Tests`.Tally()
        let connection = `Fetching Tests`.Tallied(tally: tally)

        #expect(try Sample.fetch.one(connection) == Sample(id: 1))
        #expect(try Sample.select { $0.id }.fetch.one(connection) == 1)
        #expect(try Sample.select { ($0.id, $0.id) }.fetch.one(connection).map { [$0, $1] } == [1, 1])
        #expect(try Sample.join(Sample.all) { $0.id.eq($1.id) }.fetch.one(connection).map { [$0.id, $1.id] } == [1, 1])
        #expect(tally.decodes == 4)
    }
}

extension `Fetching Tests`.`Edge Case` {
    @Test func `a negative count is the statement's decoding error, not a cardinal`() async {
        let database = SQL.Recording()
        database.script([SQL.Row(["count": .int(-1)])])
        let error = await #expect(throws: ISO.`9075`.Error.self) {
            try await database.read { connection throws(ISO.`9075`.Error) in
                try `Fetching Tests`.Sample.fetch.count(connection)
            }
        }
        #expect(error.map(Self.decoding) == true)
    }

    static func decoding(_ error: ISO.`9075`.Error) -> Bool {
        guard case .decoding = error else { return false }
        return true
    }
}

extension `Fetching Tests`.Unit {
    @Test(.timeLimit(.minutes(1))) func `a page reads one row past its limit, to tell whether more are left`() async throws {
        let database = SQL.Recording()
        let rows = (1...3).map { SQL.Row(["id": .int($0)]) }
        database.script(rows)
        database.script(rows)
        let pages = try await database.read { connection throws(ISO.`9075`.Error) in
            (
                try `Fetching Tests`.Sample.all.fetch.page(connection, limit: 2),
                try `Fetching Tests`.Sample.all.fetch.page(connection, limit: 3)
            )
        }
        #expect(pages.0 == SQL.Page(rows: [.init(id: 1), .init(id: 2)], more: true))
        #expect(pages.1 == SQL.Page(rows: [.init(id: 1), .init(id: 2), .init(id: 3)], more: false))
        #expect(database.executed.map(\.sql).map { $0.hasSuffix("LIMIT 3") } == [true, false])
    }
}
