import ISO_9075_2
import SQL
import SQL_Macros
import Testing

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `InsertValues Tests` {
    @Test func `a conflict update with the excluded row and a filter`() throws {
        let rendered = try sql(
            Reminder.insert(values: { Reminder.Draft(title: "a") }, onConflictDoUpdate: { updates, excluded in updates.title = excluded.title }, where: { row, _ in row.isCompleted })
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nON CONFLICT DO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `a conflict update of the row and a filter`() throws {
        let rendered = try sql(Reminder.insert(values: { Reminder.Draft(title: "a") }, onConflictDoUpdate: { updates in updates.isCompleted = true }, where: { $0.isCompleted }))
        #expect(
            rendered == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nON CONFLICT DO UPDATE SET \"isCompleted\" = $3\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `a conflict target with a filter and an update of the row`() throws {
        let rendered = try sql(
            Reminder.insert(values: { Reminder.Draft(title: "a") }, existing: { $0.id }, where: { $0.isCompleted }, doUpdate: { updates in updates.isCompleted = true }, where: { $0.isCompleted })
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"isCompleted\" = $3\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `a conflict target with no update does nothing`() throws {
        let rendered = try sql(Reminder.insert(values: { Reminder.Draft(title: "a") }, existing: { $0.id }))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nON CONFLICT (\"id\")\nDO NOTHING")
    }

    @Test func `one column with a conflict update with the excluded row`() throws {
        let rendered = try sql(Reminder.insert({ $0.title }, values: { "a" }, onConflictDoUpdate: { updates, excluded in updates.title = excluded.title }, where: { row, _ in row.isCompleted }))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"title\")\nVALUES\n($1)\nON CONFLICT DO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\"")
    }

    @Test func `one column with a conflict update of the row`() throws {
        let rendered = try sql(Reminder.insert({ $0.title }, values: { "a" }, onConflictDoUpdate: { updates in updates.isCompleted = true }, where: { $0.isCompleted }))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"title\")\nVALUES\n($1)\nON CONFLICT DO UPDATE SET \"isCompleted\" = $2\nWHERE \"reminder\".\"isCompleted\"")
    }

    @Test func `one column with a conflict target and the excluded row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { $0.title },
                values: { "a" },
                existing: { $0.id },
                where: { $0.isCompleted },
                doUpdate: { updates, excluded in updates.title = excluded.title },
                where: { row, _ in row.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\")\nVALUES\n($1)\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `one column with a conflict target and an update of the row`() throws {
        let rendered = try sql(
            Reminder.insert({ $0.title }, values: { "a" }, existing: { $0.id }, where: { $0.isCompleted }, doUpdate: { updates in updates.isCompleted = true }, where: { $0.isCompleted })
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\")\nVALUES\n($1)\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"isCompleted\" = $2\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `one column from a select`() throws {
        let rendered = try sql(Reminder.insert({ $0.title }, select: { Reminder.select(\.title) }))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"title\")\nSELECT \"reminder\".\"title\"\nFROM \"reminder\"")
    }

    @Test func `one column from a select with a conflict update with the excluded row`() throws {
        let rendered = try sql(
            Reminder.insert({ $0.title }, select: { Reminder.select(\.title) }, onConflictDoUpdate: { updates, excluded in updates.title = excluded.title }, where: { row, _ in row.isCompleted })
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\")\nSELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE TRUE\nON CONFLICT DO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `one column from a select with a conflict target and the excluded row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { $0.title },
                select: { Reminder.select(\.title) },
                existing: { $0.id },
                where: { $0.isCompleted },
                doUpdate: { updates, excluded in updates.title = excluded.title },
                where: { row, _ in row.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\")\nSELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE TRUE\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `one column from a select with a conflict target and an update of the row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { $0.title },
                select: { Reminder.select(\.title) },
                existing: { $0.id },
                where: { $0.isCompleted },
                doUpdate: { updates in updates.isCompleted = true },
                where: { $0.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\")\nSELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE TRUE\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"isCompleted\" = $1\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `two columns with a conflict update with the excluded row`() throws {
        let rendered = try sql(
            Reminder.insert({ ($0.title, $0.isCompleted) }, values: { ("a", true) }, onConflictDoUpdate: { updates, excluded in updates.title = excluded.title }, where: { row, _ in row.isCompleted })
        )
        #expect(
            rendered == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nVALUES\n($1, $2)\nON CONFLICT DO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `two columns with a conflict update of the row`() throws {
        let rendered = try sql(Reminder.insert({ ($0.title, $0.isCompleted) }, values: { ("a", true) }, onConflictDoUpdate: { updates in updates.isCompleted = true }, where: { $0.isCompleted }))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nVALUES\n($1, $2)\nON CONFLICT DO UPDATE SET \"isCompleted\" = $3\nWHERE \"reminder\".\"isCompleted\"")
    }

    @Test func `two columns with a conflict target and the excluded row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { ($0.title, $0.isCompleted) },
                values: { ("a", true) },
                existing: { $0.id },
                where: { $0.isCompleted },
                doUpdate: { updates, excluded in updates.title = excluded.title },
                where: { row, _ in row.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nVALUES\n($1, $2)\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `two columns with a conflict target and an update of the row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { ($0.title, $0.isCompleted) },
                values: { ("a", true) },
                existing: { $0.id },
                where: { $0.isCompleted },
                doUpdate: { updates in updates.isCompleted = true },
                where: { $0.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nVALUES\n($1, $2)\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"isCompleted\" = $3\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `two columns from a select`() throws {
        let rendered = try sql(Reminder.insert({ ($0.title, $0.isCompleted) }, select: { Reminder.select { ($0.title, $0.isCompleted) } }))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nSELECT \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"")
    }

    @Test func `two columns from a select with a conflict update of the row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { ($0.title, $0.isCompleted) },
                select: { Reminder.select { ($0.title, $0.isCompleted) } },
                onConflictDoUpdate: { updates in updates.isCompleted = true },
                where: { $0.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nSELECT \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE TRUE\nON CONFLICT DO UPDATE SET \"isCompleted\" = $1\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `two columns from a select with a conflict update with the excluded row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { ($0.title, $0.isCompleted) },
                select: { Reminder.select { ($0.title, $0.isCompleted) } },
                onConflictDoUpdate: { updates, excluded in updates.title = excluded.title },
                where: { row, _ in row.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nSELECT \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE TRUE\nON CONFLICT DO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `two columns from a select with a conflict target and the excluded row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { ($0.title, $0.isCompleted) },
                select: { Reminder.select { ($0.title, $0.isCompleted) } },
                existing: { $0.id },
                where: { $0.isCompleted },
                doUpdate: { updates, excluded in updates.title = excluded.title },
                where: { row, _ in row.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nSELECT \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE TRUE\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"title\" = \"excluded\".\"title\"\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `two columns from a select with a conflict target and an update of the row`() throws {
        let rendered = try sql(
            Reminder.insert(
                { ($0.title, $0.isCompleted) },
                select: { Reminder.select { ($0.title, $0.isCompleted) } },
                existing: { $0.id },
                where: { $0.isCompleted },
                doUpdate: { updates in updates.isCompleted = true },
                where: { $0.isCompleted }
            )
        )
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"title\", \"isCompleted\")\nSELECT \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nWHERE TRUE\nON CONFLICT (\"id\")\nWHERE \"reminder\".\"isCompleted\"\nDO UPDATE SET \"isCompleted\" = $1\nWHERE \"reminder\".\"isCompleted\""
        )
    }

    @Test func `an insert of nothing takes the default values`() throws {
        let rendered = try sql(Reminder.insert())
        #expect(rendered == "INSERT INTO \"reminder\"\nDEFAULT VALUES")
    }

    @Test func `an insertion of a row`() throws {
        let rendered = try sql(Reminder.insertion(Reminder(id: 1, title: "a")))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n($1, $2, $3)")
    }

    @Test func `an upsert updates every column but the primary key`() throws {
        let rendered = try sql(Reminder.upsert(values: { Reminder.Draft(title: "a") }))
        #expect(
            rendered
                == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nON CONFLICT (\"id\")\nDO UPDATE SET \"title\" = \"excluded\".\"title\", \"isCompleted\" = \"excluded\".\"isCompleted\""
        )
    }

    @Test func `returning one column`() throws {
        let rendered = try sql(Reminder.insert(values: { Reminder.Draft(title: "a") }).returning(\.title))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nRETURNING \"title\"")
    }

    @Test func `returning two columns`() throws {
        let rendered = try sql(Reminder.insert(values: { Reminder.Draft(title: "a") }).returning { ($0.id, $0.title) })
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nRETURNING \"id\", \"title\"")
    }

    @Test func `returning an expression and a column`() throws {
        let rendered = try sql(Reminder.insert(values: { Reminder.Draft(title: "a") }).returning { ($0.id + 1, $0.title) })
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nRETURNING (\"reminder\".\"id\") + ($3), \"reminder\".\"title\"")
    }

    @Test func `returning the whole row`() throws {
        let rendered = try sql(Reminder.insert(values: { Reminder.Draft(title: "a") }).returning(\.self))
        #expect(rendered == "INSERT INTO \"reminder\"\n(\"id\", \"title\", \"isCompleted\")\nVALUES\n(DEFAULT, $1, $2)\nRETURNING \"id\", \"title\", \"isCompleted\"")
    }
}
