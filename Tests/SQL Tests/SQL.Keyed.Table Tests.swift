import ISO_9075_2
import SQL
import SQL_Macros
import Testing

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Keyed.Table Tests` {
    @Test func `finding one primary key on the table`() throws {
        let rendered = try sql(Reminder.find(1))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1)))")
    }

    @Test func `finding several primary keys on the table`() throws {
        let rendered = try sql(Reminder.find([1, 2]))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1), ($2)))")
    }

    @Test func `finding one primary key on a filter`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).find(1))
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") IN (($1)))"
        )
    }

    @Test func `finding several primary keys on a filter`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).find([1, 2]))
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") IN (($1), ($2)))"
        )
    }

    @Test func `finding one primary key on a select`() throws {
        let rendered = try sql(Reminder.select(\.title).find(1))
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1)))")
    }

    @Test func `finding several primary keys on a select`() throws {
        let rendered = try sql(Reminder.select(\.title).find([1, 2]))
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1), ($2)))")
    }

    @Test func `finding one primary key on an update`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.find(1))
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nWHERE ((\"reminder\".\"id\") IN (($2)))")
    }

    @Test func `finding several primary keys on an update`() throws {
        let rendered = try sql(Reminder.update { $0.isCompleted = true }.find([1, 2]))
        #expect(rendered == "UPDATE \"reminder\"\nSET \"isCompleted\" = $1\nWHERE ((\"reminder\".\"id\") IN (($2), ($3)))")
    }

    @Test func `finding one primary key on a delete`() throws {
        let rendered = try sql(Reminder.delete().find(1))
        #expect(rendered == "DELETE FROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1)))")
    }

    @Test func `finding several primary keys on a delete`() throws {
        let rendered = try sql(Reminder.delete().find([1, 2]))
        #expect(rendered == "DELETE FROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1), ($2)))")
    }

    @Test func `finding one primary key on the draft`() throws {
        let rendered = try sql(Reminder.Draft.find(1))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1)))")
    }

    @Test func `finding several primary keys on the draft`() throws {
        let rendered = try sql(Reminder.Draft.find([1, 2]))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") IN (($1), ($2)))")
    }

    @Test func `finding one primary key on a filtered draft`() throws {
        let rendered = try sql(Reminder.Draft.where(\.isCompleted).find(1))
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") IN (($1)))"
        )
    }

    @Test func `finding several primary keys on a filtered draft`() throws {
        let rendered = try sql(Reminder.Draft.where(\.isCompleted).find([1, 2]))
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") IN (($1), ($2)))"
        )
    }

    @Test func `every draft`() throws {
        let rendered = try sql(Reminder.Draft.all)
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"")
    }

    @Test func `counting the primary keys`() throws {
        let rendered = try sql(Reminder.select { $0.count() })
        #expect(rendered == "SELECT count(\"reminder\".\"id\")\nFROM \"reminder\"")
    }

    @Test func `finding primary keys on a select, an update and a delete of the draft`() throws {
        let one = "WHERE ((\"reminder\".\"id\") IN (($1)))"
        let two = "WHERE ((\"reminder\".\"id\") IN (($1), ($2)))"
        #expect(try sql(Reminder.Draft.select(\.title).find(1)).hasSuffix(one))
        #expect(try sql(Reminder.Draft.select(\.title).find([1, 2])).hasSuffix(two))
        #expect(try sql(Reminder.Draft.delete().find(1)).hasSuffix(one))
        #expect(try sql(Reminder.Draft.delete().find([1, 2])).hasSuffix(two))
        #expect(try sql(Reminder.Draft.update { $0.isCompleted = true }.find(1)).hasSuffix("IN (($2)))"))
        #expect(try sql(Reminder.Draft.update { $0.isCompleted = true }.find([1, 2])).hasSuffix("IN (($2), ($3)))"))
    }

    @Test func `a row gives its primary key`() {
        #expect(Reminder(id: 4, title: "a").primaryKey == 4)
    }
}
