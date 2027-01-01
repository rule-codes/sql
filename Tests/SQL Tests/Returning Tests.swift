import Cardinal
import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Macros
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite struct `Returning Tests` {
    @Test func `an update answers with a computed value of each row`() throws {
        let statement = Reminder.all.update { $0.isCompleted = true }.returning { ($0.id, $0.id + 1) }
        #expect(
            try Numbered().render(statement.query)
                == ISO.`9075`.`2`.Rendering(
                    sql: """
                        UPDATE "reminder"
                        SET "isCompleted" = $1
                        RETURNING "reminder"."id", ("reminder"."id") + ($2)
                        """,
                    values: [.bool(true), .int(1)]
                )
        )
    }

    @Test func `a delete answers with a computed value of each row`() throws {
        let statement = Reminder.all.delete().returning { ($0.id, $0.id + 1) }
        #expect(
            try Numbered().render(statement.query)
                == ISO.`9075`.`2`.Rendering(
                    sql: """
                        DELETE FROM "reminder"
                        RETURNING "reminder"."id", ("reminder"."id") + ($1)
                        """,
                    values: [.int(1)]
                )
        )
    }

    @Test(.hang) func `a query asks the engine whether it has a row`() async throws {
        let database = SQL.Recording()
        database.script([SQL.Row(["exists": .int(1)])])
        let found = try await database.read { connection throws(ISO.`9075`.`3`.Error) in
            try Reminder.where { $0.isCompleted }.fetch.exists(connection)
        }
        #expect(found)
        #expect(
            database.executed.map(\.sql) == [
                """
                SELECT EXISTS (
                  SELECT "reminder"."id", "reminder"."title", "reminder"."isCompleted"
                  FROM "reminder"
                  WHERE ("reminder"."isCompleted")
                )
                """
            ]
        )
    }
}
