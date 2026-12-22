import ISO_9075
import SQL
import SQL_Macros
import Testing

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Where Tests` {
    @Test func `a predicate given as a closure`() throws {
        let rendered = try sql(Reminder.where { $0.id > 1 })
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"id\") > ($1))")
    }

    @Test func `two filters added`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted) + Reminder.where { $0.id > 1 })
        #expect(
            rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `two filters joined by and`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted) && Reminder.where { $0.id > 1 })
        #expect(
            rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") > ($1)))"
        )
    }

    @Test func `two filters joined by or`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted) || Reminder.where { $0.id > 1 })
        #expect(
            rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE ((\"reminder\".\"isCompleted\") OR ((\"reminder\".\"id\") > ($1)))"
        )
    }

    @Test func `a negated filter`() throws {
        let rendered = try sql(!Reminder.where(\.isCompleted))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (NOT (\"reminder\".\"isCompleted\"))")
    }

    @Test func `a filter narrowed by a key path`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).where(\.isCompleted))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")")
    }

    @Test func `a filter narrowed by an expression`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).where { $0.id.eq(1) })
        #expect(
            rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") = ($1))"
        )
    }

    @Test func `a filter narrowed by a builder`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).where { $0.id > 1 })
        #expect(
            rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\") AND ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `grouping by two columns`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).group { ($0.id, $0.title) })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")\nGROUP BY \"reminder\".\"id\", \"reminder\".\"title\""
        )
    }

    @Test func `a having clause`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).group(by: \.id).having { $0.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")\nGROUP BY \"reminder\".\"id\"\nHAVING ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `a limit built from the columns`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).limit { _ in 2 })
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")\nLIMIT $1")
    }

    @Test func `an offset built from the columns`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).limit(3).offset { _ in 2 })
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")\nLIMIT $1 OFFSET $2")
    }

    @Test func `a filtered count`() throws {
        let rendered = try sql(Reminder.where(\.isCompleted).count { $0.id > 1 })
        #expect(rendered == "SELECT count(*) FILTER (WHERE (\"reminder\".\"id\") > ($1))\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")")
    }
}
