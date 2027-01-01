import Cardinal
import ISO_9075_3
import SQL
import SQL_Macros
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Fetching Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}

    @Table("fetching_samples")
    struct Sample: Equatable {
        let id: Int
    }

    struct Numbered: ISO.`9075`.`2`.Dialect {
        func placeholder(_ position: Ordinal) -> String { "$\(position)" }
    }

    final class Tally {
        var decodes = 0
    }

    struct Tallied: ISO.`9075`.`3`.Connection {
        let dialect = Numbered()
        let tally: Tally
        let rows = (1...4).map { SQL.Row(["id": .int($0), "other": .int($0)]) }

        func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal { 0 }

        func fetchAll<Value>(
            _ statement: ISO.`9075`.`2`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> [Value] {
            try rows.map { row throws(ISO.`9075`.`3`.Error) in
                tally.decodes += 1
                return try decode(row)
            }
        }

        func fetchOne<Value>(
            _ statement: ISO.`9075`.`2`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> Value? {
            try rows.first.map { row throws(ISO.`9075`.`3`.Error) in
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
        let count = try await database.read { connection throws(ISO.`9075`.`3`.Error) in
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
        let error = await #expect(throws: ISO.`9075`.`3`.Error.self) {
            try await database.read { connection throws(ISO.`9075`.`3`.Error) in
                try `Fetching Tests`.Sample.fetch.count(connection)
            }
        }
        #expect(error.map(Self.decoding) == true)
    }

    static func decoding(_ error: ISO.`9075`.`3`.Error) -> Bool {
        guard case .decoding = error else { return false }
        return true
    }
}

extension `Fetching Tests`.Unit {
    @Test func `a page reads one row past its limit, to tell whether more are left`() async throws {
        let database = SQL.Recording()
        let rows = (1...3).map { SQL.Row(["id": .int($0), "id 2": .int($0)]) }
        database.script(rows)
        database.script(rows)
        let pages = try await database.read { connection throws(ISO.`9075`.`3`.Error) in
            (
                try `Fetching Tests`.Sample.all.fetch.page(connection, after: nil, limit: 2).page,
                try `Fetching Tests`.Sample.all.fetch.page(connection, after: nil, limit: 3).page
            )
        }
        #expect(pages.0 == SQL.Page(rows: [.init(id: 1), .init(id: 2)], more: true))
        #expect(pages.1 == SQL.Page(rows: [.init(id: 1), .init(id: 2), .init(id: 3)], more: false))
        #expect(database.executed.map(\.sql).map { $0.hasSuffix("LIMIT 3") } == [true, false])
    }
}

extension `Fetching Tests`.Unit {
    @Test func `every form of all reads the rows of its statement`() throws {
        typealias Sample = `Fetching Tests`.Sample
        let connection = `Fetching Tests`.Tallied(tally: .init())
        let ids = [1, 2, 3, 4]

        #expect(try Sample.fetch.all(connection).map(\.id) == ids)
        #expect(try Sample.all.fetch.all(connection).map(\.id) == ids)
        #expect(try Sample.select { $0.id }.fetch.all(connection) == ids)
        let pairs: [(Int, Int)] = try Sample.select { ($0.id, $0.id) }.fetch.all(connection)
        #expect(pairs.map { $0.1 } == ids)
        let joined = try Sample.join(Sample.all) { $0.id.eq($1.id) }.fetch.all(connection)
        #expect(joined.map { $0.1.id } == ids)
    }

    @Test func `every form of all with a maximum asks for at most one row past it`() async throws {
        typealias Sample = `Fetching Tests`.Sample
        let database = SQL.Recording()
        for _ in 1...4 { database.script([SQL.Row(["id": .int(1), "other": .int(1)])]) }
        try await database.read { connection throws(ISO.`9075`.`3`.Error) in
            let rows = try Sample.all.fetch.all(connection, maximum: 2)
            let values = try Sample.select { $0.id }.fetch.all(connection, maximum: 2)
            let pairs: [(Int, Int)] = try Sample.select { ($0.id, $0.id) }.fetch.all(connection, maximum: 2)
            let joined = try Sample.join(Sample.all) { $0.id.eq($1.id) }.fetch.all(connection, maximum: 2)
            #expect([rows.count, values.count, pairs.count, joined.count] == [1, 1, 1, 1])
        }
        #expect(database.executed.map(\.sql).allSatisfy { $0.hasSuffix("LIMIT 3") })
    }

    @Test func `a page of one column reads its values`() throws {
        let connection = `Fetching Tests`.Tallied(tally: .init())
        let page = try `Fetching Tests`.Sample.all.fetch.page(connection, select: { $0.id }, after: nil, limit: 4).page
        #expect(page == SQL.Page(rows: [1, 2, 3, 4], more: false))
    }
}

extension `Fetching Tests`.`Edge Case` {
    @Test func `no answer is no row and a count of zero`() async throws {
        let database = SQL.Recording()
        let answer = try await database.read { connection throws(ISO.`9075`.`3`.Error) in
            (
                try `Fetching Tests`.Sample.all.fetch.exists(connection),
                try `Fetching Tests`.Sample.fetch.count(connection)
            )
        }
        #expect(answer.0 == false)
        #expect(answer.1 == 0)
    }
}

extension `Fetching Tests`.Unit {
    @Test func `fetching each decodes the rows of a typed statement and stops when told`() throws {
        typealias Sample = `Fetching Tests`.Sample
        let connection = `Fetching Tests`.Tallied(tally: `Fetching Tests`.Tally())
        var seen: [Int] = []

        try Sample.fetch.each(connection) { sample in
            seen.append(sample.id)
            return sample.id < 2 ? .proceed : .stop
        }
        try Sample.select { $0.id }.fetch.each(connection) { id in
            seen.append(id)
            return .stop
        }
        try Sample.select { ($0.id, $0.id) }.fetch.each(connection) { first, second in
            seen.append(first + second)
            return .stop
        }
        try Sample.join(Sample.all) { $0.id.eq($1.id) }.fetch.each(connection) { left, right in
            seen.append(left.id + right.id)
            return .stop
        }
        #expect(seen == [1, 2, 1, 2, 2])
    }
}

extension `Fetching Tests`.`Edge Case` {
    @Test func `a row that cannot be read is a decoding error, in every form that reads rows`() {
        typealias Sample = `Fetching Tests`.Sample
        struct Text: ISO.`9075`.`3`.Connection {
            let dialect = `Fetching Tests`.Numbered()

            func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal { 0 }

            func fetchAll<Value>(
                _ statement: ISO.`9075`.`2`.Rendering,
                decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
            ) throws(ISO.`9075`.`3`.Error) -> [Value] {
                [try decode(SQL.Row(["id": .text("one")]))]
            }
        }
        let connection = Text()
        let expected = ISO.`9075`.`3`.Error.decoding("\(SQL.Query.Decoding.Error.typeMismatch(expected: "Int64 in column 0, found \(ISO.`9075`.`2`.Value.text("one"))"))")
        #expect(throws: expected) { try Sample.select { $0.id }.fetch.all(connection) }
        #expect(throws: expected) { try Sample.select { $0.id }.fetch.one(connection) }
        #expect(throws: expected) { try Sample.select { $0.id }.fetch.all(connection, maximum: 2) }
        do throws(ISO.`9075`.`3`.Failure<Never>) {
            try Sample.select { $0.id }.fetch.each(connection) { _ in .proceed }
            Issue.record("a row that cannot be read is passed on")
        } catch {
            #expect(error == .database(expected))
        }
    }

    @Test func `a statement fetches as the failure asked for`() throws {
        enum Refused: SQL.Failure, Equatable {
            case database(ISO.`9075`.`3`.Error)

            init(_ error: ISO.`9075`.`3`.Error) { self = .database(error) }
        }
        let connection = `Fetching Tests`.Tallied(tally: .init())
        #expect(try `Fetching Tests`.Sample.select { $0.id }.fetching(as: Refused.self).all(connection) == [1, 2, 3, 4])
        #expect(throws: Refused.self) { try `Fetching Tests`.Sample.select { $0.id }.fetching(as: Refused.self).all(connection, maximum: 3) }
    }
}
