import ISO_9075_2
import SQL
import SQL_Macros
import Testing

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Update Tests` {
    @Test func `an update of a row by its primary key`() throws {
        let rendered = try sql(Reminder.update(Reminder(id: 1, title: "a")))
        #expect(rendered == "UPDATE \"reminder\"\nSET \"title\" = $1, \"isCompleted\" = $2\nWHERE ((\"reminder\".\"id\") = ($3))")
    }

    @Test func `an update filtered by a key path`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.where(\.isCompleted))
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nWHERE (\"reminder\".\"isCompleted\")")
    }

    @Test func `an update filtered by an expression`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.where { $0.id.eq(1) })
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nWHERE ((\"reminder\".\"id\") = ($2))")
    }

    @Test func `an update filtered by a builder`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.where { $0.id > 1 })
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nWHERE ((\"reminder\".\"id\") > ($2))")
    }

    @Test func `an update returning one column`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.returning(\.title))
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nRETURNING \"title\"")
    }

    @Test func `an update returning two columns`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.returning { ($0.id, $0.title) })
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nRETURNING \"id\", \"title\"")
    }

    @Test func `an update returning the whole row`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.returning(\.self))
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nRETURNING \"id\", \"title\", \"isCompleted\"")
    }
}
