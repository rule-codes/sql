import ISO_9075_2
import SQL
import SQL_Macros
import SQL_Test_Support
import Testing

@Table("ledger", schema: "books")
private struct Ledger {
    let id: Int
    var note: String?
}

private enum Other: SQL.Alias {}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Table Tests` {
    @Test func `a row is a select of its values, and an expression of them`() throws {
        let row = Ledger(id: 1, note: nil)
        let query = try Numbered().render(row.query)
        #expect(query.sql == "SELECT $1 AS \"id\", NULL AS \"note\"")
        #expect(query.values == [.int(1)])
        #expect(try Numbered().render(row.fragment).sql == "$1, NULL")
        #expect(row._allFragments.count == 2)
    }

    @Test func `a table in a schema is named with it`() throws {
        #expect(try sql(Ledger.select(\.id)) == "SELECT \"books\".\"ledger\".\"id\"\nFROM \"books\".\"ledger\"")
        #expect(try sql(Ledger.delete()) == "DELETE FROM \"books\".\"ledger\"")
        #expect(try sql(Ledger.insert()).hasPrefix("INSERT INTO \"books\".\"ledger\""))
        #expect(try sql(Ledger.update { $0.note = #bind("a") }).hasPrefix("UPDATE \"books\".\"ledger\""))
    }

    @Test func `the newest row of each group is the first of its window`() throws {
        let statement = Subtask.newest {
            $0.reminderID
        } by: {
            $0.id
        }
        #expect(
            try sql(statement) == """
                SELECT "subtask"."id", "subtask"."reminderID", "subtask"."name"
                FROM (SELECT "subtask"."id", "subtask"."reminderID", "subtask"."name", row_number() OVER (PARTITION BY "subtask"."reminderID" ORDER BY "subtask"."id" DESC NULLS LAST) AS "_newest"
                FROM "subtask") AS "subtask"
                WHERE ("subtask"."_newest" = 1)
                """
        )
        #expect(
            try sql(
                Subtask.where { $0.id > 1 }.newest {
                    $0.reminderID
                } by: {
                    $0.id
                }
            ).contains("WHERE ((\"subtask\".\"id\") > ($1))) AS")
        )
    }

    @Test func `a table has no rows, all of them, or each of its columns`() throws {
        #expect(try sql(Reminder.none).isEmpty)
        #expect(Reminder.title.name == "title")
        #expect(try sql(Reminder.all.star()) == sql(Reminder.all))
        #expect(Reminder.columns._allFragments.count == 3)
        #expect(Reminder.Definition._columnWidth == 3)
        #expect(Never.Definition.all.isEmpty)
        #expect(Never.Definition.writable.isEmpty)
        #expect(Never.columns._allFragments.isEmpty)
    }

    @Test func `no row reads as Never`() {
        var row = SQL.Query.Decoding.Row(row: SQL.Row(["value": .int(1)]))
        #expect(throws: SQL.Query.Decoding.Error.self) { try Never(decoder: &row) }
    }

    @Test func `an optional row writes NULL for each of its columns when it is absent`() throws {
        let absent: Reminder? = nil
        #expect(try Numbered().render(absent.fragment).sql == "NULL, NULL, NULL")
        #expect(Reminder?.Definition.all.map { $0.name } == ["id", "title", "isCompleted"])
        let missing: Reminder? = nil
        #expect(try Reminder?.Definition.writable.map { try Numbered().render($0.jsonEncoding("x")).sql }.count == 3)
        #expect(missing.query.segments.isEmpty == false)
        #expect(Reminder?.primary.name == "reminder")
        #expect(Reminder?.Draft(Reminder?.some(Reminder(id: 1, title: "a")))?.title == "a")
        #expect(Reminder?.Draft(Reminder?.none) == nil)
    }

    @Test func `an optional selection writes NULL under each name when it is absent`() throws {
        let absent: Lens.Columns? = nil
        #expect(try absent.all.map { try Numbered().render($0).sql } == ["NULL AS \"maker\"", "NULL AS \"focal\""])
        let present: Lens.Columns? = Lens.Columns(maker: "a", focal: 35)
        #expect(present.all.count == 2)
    }

    @Test func `the columns of Never are none`() {
        #expect(Never.Selection().all.isEmpty)
    }
}
