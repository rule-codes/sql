import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Testing

@Suite struct `Laws.statement Tests` {
    struct Turning: SQL.Loading {
        func values(
            of records: [Chest],
            from _: SQL.SelectOf<Chest>,
            _: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
        ) throws(ISO.`9075`.`3`.Error) -> [Int] { [0] + records.map(\.id).sorted() }
    }

    struct Another: SQL.Query.Select {
        typealias QueryValue = ()
        typealias From = Chest
        typealias Joins = ()

        var _selectClauses: _SelectClauses { Chest.all._selectClauses }

        var query: ISO.`9075`.`2`.Fragment { "SELECT 1" }
    }

    static let engine = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
        let rows = (1...3).map { SQL.Row(["id": .int($0), "name": .text("a"), "note": .null, "size": .int(0)]) }
        if sql.contains("UNION ALL") { return rows + rows }
        return if sql.hasSuffix("LIMIT 2") { Array(rows.prefix(2)) } else { rows }
    }

    static func scripted(_ counts: Int...) -> SQL.Recording {
        let recording = SQL.Recording()
        for count in counts { recording.script((0..<count).map { SQL.Row(["id": .int(Int64($0))]) }) }
        return recording
    }

    @Test func `a statement within a bound gives its first rows, and a statement that hides one breaks the law`() async throws {
        let whole = try await Self.engine.read { connection throws(ISO.`9075`.`3`.Error) in
            try Laws.statement(Chest.all.order(by: \.id), maximum: 1, on: connection) + Laws.statement(SQL.Expression<Int>("SELECT 1"), maximum: 1, on: connection)
        }
        #expect(whole == [])
        let hidden = try await Self.scripted(3, 1).read { connection throws(ISO.`9075`.`3`.Error) in
            try Laws.statement(SQL.Expression<Int>("SELECT 1"), maximum: 1, on: connection)
        }
        #expect(hidden.map(\.law) == ["a statement within a bound gives all its rows, or more than the bound"])
        let others = try await Self.scripted(1, 2).read { connection throws(ISO.`9075`.`3`.Error) in
            try Laws.statement(SQL.Expression<Int>("SELECT 1"), maximum: 1, on: connection)
        }
        #expect(others.map(\.law) == ["a statement within a bound gives its rows in the same order"])
    }

    @Test func `each select is the select it gives, and one that writes another query breaks the law`() {
        #expect(Laws.select(Chest.all) == [])
        #expect(Laws.select(Chest.where { $0.id.eq(1) }) == [])
        #expect(Laws.select(Chest.join(Slot.all) { $0.id.eq($1.id.place) }.order { $1.chest }.limit(2)) == [])
        #expect(Laws.select(Another()).map(\.expected) == ["SELECT 1"])
    }

    @Test func `a part of a statement gives its rows each time, and one that gives them once breaks the law`() async throws {
        let whole = try await Self.engine.read { connection throws(ISO.`9075`.`3`.Error) in
            try Laws.part(Chest.select { $0.id }, on: connection)
        }
        #expect(whole == [])
        let once = try await Self.scripted(2, 2).read { connection throws(ISO.`9075`.`3`.Error) in
            try Laws.part(Chest.select { $0.id }, on: connection)
        }
        #expect(once.map(\.law) == ["a part of a statement gives its rows each time it stands in one"])
    }

    @Test func `a loading gives one value for each row at its place, and one that does not breaks the law`() async throws {
        let whole = try await Self.engine.read { connection throws(ISO.`9075`.`3`.Error) in
            try Laws.loading(SQL.Own(\Chest.id), from: Chest.all.select(), on: connection)
                + Laws.loading(SQL.Related(Chest.all.select(), by: { $0.id }, of: { (row: Chest.Definition) in row.id }), from: Chest.all.select(), on: connection)
        }
        #expect(whole == [])
        let turned = try await Self.engine.read { connection throws(ISO.`9075`.`3`.Error) in
            try Laws.loading(Turning(), from: Chest.all.select(), on: connection)
        }
        #expect(
            turned.map(\.law) == [
                "a loading gives one value for each row",
                "a loading gives each value at the place of its row",
                "a loading of no row gives no value",
            ]
        )
    }
}
