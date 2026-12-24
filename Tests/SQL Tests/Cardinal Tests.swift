import Cardinal
import ISO_9075_2
import SQL
import SQL_Test_Support
import Testing

@Suite struct `Cardinal Tests` {
    @Test func `it binds as an integer`() {
        #expect(Cardinal(3).parameter == .int(3))
        #expect(Cardinal(UInt(Int64.max)).parameter == .int(.max))
    }

    @Test func `a count past the largest SQL integer is refused`() {
        #expect(throws: ISO.`9075`.`2`.Value.Failure.self) { try Numbered().render("\(Cardinal(UInt.max).parameter)") }
    }

    @Test(arguments: [0, 3, Int64.max]) func `a stored count is read as it was written`(_ stored: Int64) async throws {
        let database = SQL.Recording()
        database.script([SQL.Row(["count": .int(stored)])])
        let read = try await database.read { connection throws(ISO.`9075`.`3`.Error) in
            try SQL.Expression<Cardinal>("SELECT 1").fetch.one(connection)
        }
        #expect(read == Cardinal(UInt(stored)))
    }

    @Test func `a stored negative number is refused`() async {
        let database = SQL.Recording()
        database.script([SQL.Row(["count": .int(-1)])])
        await #expect(throws: ISO.`9075`.`3`.Error.self) {
            try await database.read { connection throws(ISO.`9075`.`3`.Error) in
                try SQL.Expression<Cardinal>("SELECT 1").fetch.one(connection)
            }
        }
    }
}
