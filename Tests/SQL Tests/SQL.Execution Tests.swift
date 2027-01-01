import Byte
import ISO_9075_3
import SQL
import SQL_Macros
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

private struct Refused: SQL.Failure {
    let error: ISO.`9075`.`3`.Error?
    init(_ error: ISO.`9075`.`3`.Error) { self.error = error }
}

@Suite(.hang) struct `SQL.Execution Tests` {
    @Test func `a statement without rows is executed, and says how many rows it changed`() async throws {
        let database = SQL.Recording()
        let changed = try await database.write { connection throws(ISO.`9075`.`3`.Error) in
            try Reminder.delete().execute(connection)
            return try Reminder.delete().changed(connection)
        }
        #expect(changed == 0)
        #expect(database.executed.map(\.sql) == ["DELETE FROM \"reminder\"", "DELETE FROM \"reminder\""])
    }

    @Test func `a query gives its rows as the engine returned them`() async throws {
        let database = SQL.Recording()
        let row = SQL.Row(["id": .int(1), "title": .text("a")])
        database.script([row])
        let rows = try await database.read { connection throws(ISO.`9075`.`3`.Error) in try Reminder.all.fetch.rows(connection) }
        #expect(rows == [row])
        #expect(throws: ISO.`9075`.`3`.Error.self) { try row.value(at: 2) }
    }

    @Test func `a read and a write throw the failure the caller names`() async throws {
        let database = SQL.Recording()
        let changed = try await database.write(lifting: Refused.self) { connection throws(Refused) in
            try Reminder.delete().execute(connection, as: Refused.self)
            return try Reminder.delete().changed(connection, as: Refused.self)
        }
        #expect(changed == 0)
        database.fail(.decoding("gone"))
        await #expect(throws: Refused.self) {
            try await database.read(lifting: Refused.self) { connection throws(Refused) in
                try Reminder.all.fetching(as: Refused.self).all(connection).count
            }
        }
    }

    @Test func `a database is reachable when it can be read`() async {
        let database = SQL.Recording()
        #expect(await database.reachable)
        database.fail(.decoding("gone"))
        #expect(await !database.reachable)
    }

    @Test func `an error of the engine is itself a failure of a statement`() async {
        let database = SQL.Recording()
        await #expect(throws: ISO.`9075`.`3`.Error.self) {
            try await database.read(lifting: ISO.`9075`.`3`.Error.self) { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) -> Int in throw .decoding("x") }
        }
        #expect(throws: ISO.`9075`.`3`.Error.self) { try ISO.`9075`.`3`.Error.database { () throws(ISO.`9075`.`3`.Error) -> Int in throw .decoding("x") } }
        database.fail(.decoding("gone"))
        await #expect(throws: ISO.`9075`.`3`.Error.self) {
            try await database.read(lifting: ISO.`9075`.`3`.Error.self) { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) -> Int in 1 }
        }
    }

    @Test func `text, truth and JSON are read from each form an engine gives them in`() throws {
        var row = SQL.Query.Decoding.Row(row: SQL.Row(["a": .json([]), "b": .bool(true), "c": .int(0), "d": .text("x"), "e": .int(5), "f": .null, "g": .null]))
        #expect(try row.decode(String.self)?.isEmpty == true)
        #expect(try row.decode(Bool.self) == true)
        #expect(try row.decode(Bool.self) == false)
        #expect(try row.decode(Reminder.columns.title) == "x")
        #expect(try row.decode(Int.self) == 5)
        #expect(try row.decode(Camera.columns.body.spare.focal) == Int?.none)
        #expect(try row.decode(Int.self) == nil)
    }

    @Test func `JSON is read as its text`() throws {
        var row = SQL.Query.Decoding.Row(row: SQL.Row(["a": .json("[]".utf8.map(Byte.init(bitPattern:)))]))
        #expect(try row.decode(String.self) == "[]")
    }

    @Test func `an optional column is read as one optional`() throws {
        var row = SQL.Query.Decoding.Row(row: SQL.Row(["a": .int(3), "b": .null]))
        let first: Int? = try row.decode(Camera.columns.body.spare.focal)
        let second: Int? = try row.decode(Camera.columns.body.spare.focal)
        #expect(first == 3)
        #expect(second == nil)
    }
}
