import ISO_9075_2
import SQL
import SQL_Macros
import Testing

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Delete Tests` {
    @Test func `a delete of every row`() throws {
        let rendered = try sql(Reminder.delete())
        #expect(rendered == "DELETE FROM \"reminder\"")
    }

    @Test func `a delete of one row by its primary key`() throws {
        let rendered = try sql(Reminder.delete(Reminder(id: 1)))
        #expect(rendered == "DELETE FROM \"reminder\"\nWHERE ((\"reminder\".\"id\") = ($1))")
    }

    @Test func `a delete filtered by a key path`() throws {
        let rendered = try sql(Reminder.delete().where(\.isCompleted))
        #expect(rendered == "DELETE FROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")")
    }

    @Test func `a delete filtered by an expression`() throws {
        let rendered = try sql(Reminder.delete().where { $0.id.eq(1) })
        #expect(rendered == "DELETE FROM \"reminder\"\nWHERE ((\"reminder\".\"id\") = ($1))")
    }

    @Test func `a delete filtered by a builder`() throws {
        let rendered = try sql(Reminder.delete().where { $0.id > 1 })
        #expect(rendered == "DELETE FROM \"reminder\"\nWHERE ((\"reminder\".\"id\") > ($1))")
    }

    @Test func `a delete returning one column`() throws {
        let rendered = try sql(Reminder.delete().returning(\.title))
        #expect(rendered == "DELETE FROM \"reminder\"\nRETURNING \"title\"")
    }

    @Test func `a delete returning two columns`() throws {
        let rendered = try sql(Reminder.delete().returning { ($0.id, $0.title) })
        #expect(rendered == "DELETE FROM \"reminder\"\nRETURNING \"id\", \"title\"")
    }

    @Test func `a delete returning the whole row`() throws {
        let rendered = try sql(Reminder.delete().returning(\.self))
        #expect(rendered == "DELETE FROM \"reminder\"\nRETURNING \"id\", \"title\", \"isCompleted\"")
    }
}
