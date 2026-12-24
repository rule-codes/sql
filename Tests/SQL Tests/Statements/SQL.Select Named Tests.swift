import ISO_9075_2
import SQL
import SQL_Macros
import Testing

extension Reminder {
    static let open = Reminder.where { $0.isCompleted.eq(false) }
    static let titled = Reminder.select(\.title)
    static let summary = Reminder.select { ($0.title, $0.isCompleted) }
    static let everything = Reminder.select { ($0.id, $0.title, $0.isCompleted) }
    static let named = Reminder.join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
    static let tagged = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
    static let wide = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }
        .join(Tagging.all) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        .select { ($0.id, $0.title, $1.name, $2.id) }
}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Select Named Tests` {
    @Test func `a select takes a filter that its table names`() throws {
        let statement: SQL.Select<String, Reminder, ()> = Reminder.select(\.title).open
        #expect(try sql(statement) == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"isCompleted\") = ($1))")
    }

    @Test func `a select takes the columns of a select that its table names`() throws {
        let one: SQL.Select<(Int, String), Reminder, ()> = Reminder.select(\.id).titled
        #expect(try sql(one) == "SELECT \"reminder\".\"id\", \"reminder\".\"title\"\nFROM \"reminder\"")
        let two: SQL.Select<(Int, String, Bool), Reminder, ()> = Reminder.select(\.id).summary
        #expect(try sql(two) == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"")
        let alone: SQL.Select<(Int, String, Bool), Reminder, ()> = Reminder.all.distinct().everything
        #expect(try sql(alone) == "SELECT DISTINCT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"")
        let scalar: SQL.Select<String, Reminder, ()> = Reminder.all.distinct().titled
        #expect(try sql(scalar) == "SELECT DISTINCT \"reminder\".\"title\"\nFROM \"reminder\"")
    }

    @Test func `a select takes the joins of a select that its table names`() throws {
        let one: SQL.Select<(Int, String), Reminder, Subtask> = Reminder.select(\.id).named
        #expect(try sql(one) == "SELECT \"reminder\".\"id\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")")
        let two: SQL.Select<Int, Reminder, (Subtask, Tagging)> = Reminder.select(\.id).tagged
        #expect(try sql(two).hasPrefix("SELECT \"reminder\".\"id\"\nFROM \"reminder\"\nJOIN \"subtask\" ON "))
        let after = Reminder.join(Annotation.all) { $0.id.eq($1.reminderID) }.named
        let typed: SQL.Select<String, Reminder, (Annotation, Subtask)> = after
        #expect(try sql(typed).hasPrefix("SELECT \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"annotation\" ON "))
    }

    @Test func `a select of a draft takes what its table names`() throws {
        let filter: SQL.Select<Int?, Reminder.Draft, ()> = Reminder.Draft.select(\.id).open
        #expect(try sql(filter) == "SELECT \"reminder\".\"id\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"isCompleted\") = ($1))")
        let summary: SQL.Select<(String, String, Bool), Reminder.Draft, ()> = Reminder.Draft.select(\.title).summary
        #expect(try sql(summary) == "SELECT \"reminder\".\"title\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"")
        let joined: SQL.Select<(String, String), Reminder.Draft, Subtask> = Reminder.Draft.select(\.title).named
        #expect(try sql(joined) == "SELECT \"reminder\".\"title\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")")
    }

    @Test func `a select that joins takes columns and joins of a select that joins`() throws {
        let joined = Reminder.join(Annotation.all) { $0.id.eq($1.reminderID) }
            .join(Marker.all) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        let every: SQL.Select<(Int, String, String, Int), Reminder, (Annotation, Marker, Subtask, Tagging)> = joined.wide
        #expect(try sql(every).split(separator: "JOIN ").count == 5)
        let statement: SQL.Select<(Bool, Int, Int, String, String, Int), Reminder, (Annotation, Marker, Subtask, Tagging)> =
            joined.select { ($0.isCompleted, $2.id) }.wide
        #expect(
            try sql(statement) == """
                SELECT "reminder"."isCompleted", "marker"."id", "reminder"."id", "reminder"."title", "subtask"."name", "tagging"."id"
                FROM "reminder"
                JOIN "annotation" ON ("reminder"."id") = ("annotation"."reminderID")
                JOIN "marker" ON (("reminder"."id") = ("annotation"."reminderID")) AND (("reminder"."id") = ("marker"."reminderID"))
                JOIN "subtask" ON ("reminder"."id") = ("subtask"."reminderID")
                JOIN "tagging" ON (("reminder"."id") = ("subtask"."reminderID")) AND (("reminder"."id") = ("tagging"."reminderID"))
                """
        )
        let filtered = statement.where { _, annotation, _, _, tagging in annotation.id.eq(tagging.id) }.open
        #expect(try sql(filtered).contains("WHERE (("))
        let draft: SQL.Select<(String, Int, String, String, Int), Reminder.Draft, (Subtask, Tagging)> = Reminder.Draft.select(\.title).wide
        #expect(try sql(draft).split(separator: "JOIN ").count == 3)
    }
}
