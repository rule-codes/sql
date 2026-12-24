import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Table
struct Tagging {
    let id: Int
    var reminderID: Int
}

@Table
struct Annotation {
    let id: Int
    var reminderID: Int
}

@Table
struct Marker {
    let id: Int
    var reminderID: Int
}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

private func joins(_ fragment: ISO.`9075`.`2`.Fragment) throws(ISO.`9075`.`2`.Value.Failure) -> [String] {
    try Numbered().render(fragment).sql.split(separator: "\n").compactMap { line in
        guard line.contains("JOIN ") else { return nil }
        return String(line.split(separator: " ON ")[0])
    }
}

@Suite struct `SQL.Select Tests` {
    @Test func `inner join of two selects with columns`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#])
    }

    @Test func `inner join of columns on an instance that already joins, with a select that joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(Annotation.join(Marker.all) { $0.reminderID.eq($1.reminderID) }) {
            $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) && $0.id.eq($3.reminderID)
        }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"JOIN "annotation""#, #"JOIN "marker""#])
    }

    @Test func `inner join of columns on an instance that already joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(Tagging.select(\.id)) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `inner join of a count with a select that joins`() throws {
        let statement = Reminder.count().join(Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `inner join of a count with a table`() throws {
        let statement = Reminder.count().join(Subtask.all) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#])
    }

    @Test func `inner join of a joined select with one more table`() throws {
        let statement = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `inner join of a table with a select that joins`() throws {
        let statement = Reminder.join(Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `inner join of a table with a select`() throws {
        let statement = Reminder.join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#])
    }

    @Test func `inner join of a filter with a select`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#])
    }

    @Test func `inner join of a filter with a select that joins`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `left outer join of two selects with columns`() throws {
        let statement = Reminder.select(\.title).join(left: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"LEFT JOIN "subtask""#])
    }

    @Test func `left outer join of columns on an instance that already joins, with a select that joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(left: Annotation.join(Marker.all) { $0.reminderID.eq($1.reminderID) }) {
            $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) && $0.id.eq($3.reminderID)
        }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"LEFT JOIN "annotation""#, #"JOIN "marker""#])
    }

    @Test func `left outer join of columns on an instance that already joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(left: Tagging.select(\.id)) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"LEFT JOIN "tagging""#])
    }

    @Test func `left outer join of a count with a select that joins`() throws {
        let statement = Reminder.count().join(left: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"LEFT JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `left outer join of a count with a table`() throws {
        let statement = Reminder.count().join(left: Subtask.all) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"LEFT JOIN "subtask""#])
    }

    @Test func `left outer join of a joined select with one more table`() throws {
        let statement = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(left: Tagging.all) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"LEFT JOIN "tagging""#])
    }

    @Test func `left outer join of a table with a select that joins`() throws {
        let statement = Reminder.join(left: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"LEFT JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `left outer join of a table with a select`() throws {
        let statement = Reminder.join(left: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"LEFT JOIN "subtask""#])
    }

    @Test func `left outer join of a filter with a select`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(left: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"LEFT JOIN "subtask""#])
    }

    @Test func `left outer join of a filter with a select that joins`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(left: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"LEFT JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `right outer join of two selects with columns`() throws {
        let statement = Reminder.select(\.title).join(right: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"RIGHT JOIN "subtask""#])
    }

    @Test func `right outer join of columns on an instance that already joins, with a select that joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(right: Annotation.join(Marker.all) { $0.reminderID.eq($1.reminderID) }) {
            $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) && $0.id.eq($3.reminderID)
        }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"RIGHT JOIN "annotation""#, #"JOIN "marker""#])
    }

    @Test func `right outer join of columns on an instance that already joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(right: Tagging.select(\.id)) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"RIGHT JOIN "tagging""#])
    }

    @Test func `right outer join of a count with a select that joins`() throws {
        let statement = Reminder.count().join(right: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"RIGHT JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `right outer join of a count with a table`() throws {
        let statement = Reminder.count().join(right: Subtask.all) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"RIGHT JOIN "subtask""#])
    }

    @Test func `right outer join of a joined select with one more table`() throws {
        let statement = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(right: Tagging.all) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"RIGHT JOIN "tagging""#])
    }

    @Test func `right outer join of a table with a select that joins`() throws {
        let statement = Reminder.join(right: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"RIGHT JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `right outer join of a table with a select`() throws {
        let statement = Reminder.join(right: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"RIGHT JOIN "subtask""#])
    }

    @Test func `right outer join of a filter with a select`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(right: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"RIGHT JOIN "subtask""#])
    }

    @Test func `right outer join of a filter with a select that joins`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(right: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"RIGHT JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `full outer join of two selects with columns`() throws {
        let statement = Reminder.select(\.title).join(full: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"FULL JOIN "subtask""#])
    }

    @Test func `full outer join of columns on an instance that already joins, with a select that joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(full: Annotation.join(Marker.all) { $0.reminderID.eq($1.reminderID) }) {
            $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) && $0.id.eq($3.reminderID)
        }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"FULL JOIN "annotation""#, #"JOIN "marker""#])
    }

    @Test func `full outer join of columns on an instance that already joins`() throws {
        let statement = Reminder.select(\.title).join(Subtask.select(\.name)) { $0.id.eq($1.reminderID) }.join(full: Tagging.select(\.id)) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"FULL JOIN "tagging""#])
    }

    @Test func `full outer join of a count with a select that joins`() throws {
        let statement = Reminder.count().join(full: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"FULL JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `full outer join of a count with a table`() throws {
        let statement = Reminder.count().join(full: Subtask.all) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"FULL JOIN "subtask""#])
    }

    @Test func `full outer join of a joined select with one more table`() throws {
        let statement = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(full: Tagging.all) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"JOIN "subtask""#, #"FULL JOIN "tagging""#])
    }

    @Test func `full outer join of a table with a select that joins`() throws {
        let statement = Reminder.join(full: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"FULL JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `full outer join of a table with a select`() throws {
        let statement = Reminder.join(full: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"FULL JOIN "subtask""#])
    }

    @Test func `full outer join of a filter with a select`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(full: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
        #expect(try joins(statement.query) == [#"FULL JOIN "subtask""#])
    }

    @Test func `full outer join of a filter with a select that joins`() throws {
        let statement = Reminder.where { $0.isCompleted.eq(false) }.join(full: Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }) { $0.id.eq($1.reminderID) && $0.id.eq($2.reminderID) }
        #expect(try joins(statement.query) == [#"FULL JOIN "subtask""#, #"JOIN "tagging""#])
    }

    @Test func `a join filtered by an expression`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.where { r, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nWHERE ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `a join filtered by a builder`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.where { r, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nWHERE ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `a join grouped by one column`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.group { r, _ in r.id })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nGROUP BY \"reminder\".\"id\""
        )
    }

    @Test func `a join grouped by two columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.group { r, _ in (r.id, r.title) })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nGROUP BY \"reminder\".\"id\", \"reminder\".\"title\""
        )
    }

    @Test func `a join with a having expression`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.group { r, _ in r.id }.having { r, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nGROUP BY \"reminder\".\"id\"\nHAVING ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `a join with a having builder`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.group { r, _ in r.id }.having { r, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nGROUP BY \"reminder\".\"id\"\nHAVING ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `a join ordered by its columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.order { r, _ in r.title })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nORDER BY \"reminder\".\"title\""
        )
    }

    @Test func `a join limited from its columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.limit { _, _ in 2 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nLIMIT $1"
        )
    }

    @Test func `a join offset from its columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.limit(3).offset { _, _ in 2 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nLIMIT $1 OFFSET $2"
        )
    }

    @Test func `a join counted`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.count())
        #expect(rendered == "SELECT count(*)\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")")
    }

    @Test func `a join counted with a filter`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.count { r, _ in r.id > 1 })
        #expect(rendered == "SELECT count(*) FILTER (WHERE (\"reminder\".\"id\") > ($1))\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")")
    }

    @Test func `a join with columns counted`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.select { r, _ in (r.id, r.title) }.count())
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", count(*)\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")")
    }

    @Test func `a join with columns counted with a filter`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.select { r, _ in (r.id, r.title) }.count { r, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", count(*) FILTER (WHERE (\"reminder\".\"id\") > ($1))\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")"
        )
    }

    @Test func `two joins filtered by an expression`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.where { r, _, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nWHERE ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `two joins filtered by a builder`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.where { r, _, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nWHERE ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `two joins grouped by one column`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.group { r, _, _ in r.id })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nGROUP BY \"reminder\".\"id\""
        )
    }

    @Test func `two joins grouped by two columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.group { r, _, _ in (r.id, r.title) })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nGROUP BY \"reminder\".\"id\", \"reminder\".\"title\""
        )
    }

    @Test func `two joins with a having expression`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.group { r, _, _ in r.id }.having { r, _, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nGROUP BY \"reminder\".\"id\"\nHAVING ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `two joins with a having builder`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.group { r, _, _ in r.id }.having { r, _, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nGROUP BY \"reminder\".\"id\"\nHAVING ((\"reminder\".\"id\") > ($1))"
        )
    }

    @Test func `two joins ordered by its columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.order { r, _, _ in r.title })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nORDER BY \"reminder\".\"title\""
        )
    }

    @Test func `a fourth and a fifth table join by the columns of any table before them`() throws {
        let tagged = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { r, _, t in r.id.eq(t.reminderID) }
        let annotated = tagged.join(Annotation.all) { _, _, t, a in a.id.eq(t.reminderID) }
        let rendered = try sql(annotated.join(Marker.all) { _, _, _, a, m in m.id.eq(a.id) }.select { _, _, _, a, _ in a.id })
        #expect(rendered.hasSuffix(#"ON ("annotation"."id") = ("tagging"."reminderID")\#nJOIN "marker" ON ("marker"."id") = ("annotation"."id")"#), "\(rendered)")
    }

    @Test func `two joins limited from its columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.limit { _, _, _ in 2 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nLIMIT $1"
        )
    }

    @Test func `two joins offset from its columns`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.limit(3).offset { _, _, _ in 2 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\", \"subtask\".\"id\", \"subtask\".\"reminderID\", \"subtask\".\"name\", \"tagging\".\"id\", \"tagging\".\"reminderID\"\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")\nLIMIT $1 OFFSET $2"
        )
    }

    @Test func `two joins counted`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.count())
        #expect(
            rendered
                == "SELECT count(*)\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")"
        )
    }

    @Test func `two joins counted with a filter`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.count { r, _, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT count(*) FILTER (WHERE (\"reminder\".\"id\") > ($1))\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")"
        )
    }

    @Test func `two joins with columns counted`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.select { r, _, _ in (r.id, r.title) }.count())
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", count(*)\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")"
        )
    }

    @Test func `two joins with columns counted with a filter`() throws {
        let rendered = try sql(Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { $0.id.eq($2.reminderID) }.select { r, _, _ in (r.id, r.title) }.count { r, _, _ in r.id > 1 })
        #expect(
            rendered
                == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", count(*) FILTER (WHERE (\"reminder\".\"id\") > ($1))\nFROM \"reminder\"\nJOIN \"subtask\" ON (\"reminder\".\"id\") = (\"subtask\".\"reminderID\")\nJOIN \"tagging\" ON (\"reminder\".\"id\") = (\"tagging\".\"reminderID\")"
        )
    }

    @Test func `a select ordered by a key path`() throws {
        let rendered = try sql(Reminder.select(\.title).order(by: \.title))
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nORDER BY \"reminder\".\"title\"")
    }

    @Test func `a select filtered by a key path`() throws {
        let rendered = try sql(Reminder.select(\.title).where(\.isCompleted))
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")")
    }

    @Test func `a select and a filter`() throws {
        let rendered = try sql(Reminder.select(\.title).and(Reminder.where(\.isCompleted)))
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")")
    }

    @Test func `a select or a filter`() throws {
        let rendered = try sql(Reminder.select(\.title).where { $0.id > 1 }.or(Reminder.where(\.isCompleted)))
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE (((\"reminder\".\"id\") > ($1) OR \"reminder\".\"isCompleted\"))")
    }

    @Test func `a select without a filter or a filter`() throws {
        let rendered = try sql(Reminder.select(\.title).or(Reminder.where(\.isCompleted)))
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"\nWHERE (\"reminder\".\"isCompleted\")")
    }

    @Test func `a select of nothing`() throws {
        let rendered = try sql(Reminder.select(\.title).none)
        #expect(rendered.isEmpty)
    }

    @Test func `a select of all it holds`() throws {
        let rendered = try sql(Reminder.select(\.title).all)
        #expect(rendered == "SELECT \"reminder\".\"title\"\nFROM \"reminder\"")
    }

    @Test func `the unscoped table of a select`() throws {
        let rendered = try sql(Reminder.select(\.title).unscoped)
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"")
    }

    @Test func `a limit of the table`() throws {
        let rendered = try sql(Reminder.limit(2))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nLIMIT $1")
    }

    @Test func `a limit of the table built from its columns`() throws {
        let rendered = try sql(Reminder.limit { _ in 2 })
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nLIMIT $1")
    }

    @Test func `an offset of the table`() throws {
        let rendered = try sql(Reminder.limit(3).offset(2))
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nLIMIT $1 OFFSET $2")
    }

    @Test func `grouping the table`() throws {
        let rendered = try sql(Reminder.group { ($0.id, $0.title) })
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nGROUP BY \"reminder\".\"id\", \"reminder\".\"title\"")
    }

    @Test func `a having clause on the table`() throws {
        let rendered = try sql(Reminder.having { $0.id > 1 })
        #expect(rendered == "SELECT \"reminder\".\"id\", \"reminder\".\"title\", \"reminder\".\"isCompleted\"\nFROM \"reminder\"\nHAVING ((\"reminder\".\"id\") > ($1))")
    }

    @Test func `a filtered count of the table`() throws {
        let rendered = try sql(Reminder.count { $0.id > 1 })
        #expect(rendered == "SELECT count(*) FILTER (WHERE (\"reminder\".\"id\") > ($1))\nFROM \"reminder\"")
    }

    @Test func `values of one expression filtered and ordered`() throws {
        let rendered = try sql(SQL.Select(1).where { $0 > 0 }.order { $0 })
        #expect(rendered == "SELECT $1\nWHERE (($2) > ($3))\nORDER BY 1")
    }

    @Test func `a fourth table joins left, right and full by the columns of any table before it`() throws {
        let tagged = Reminder.join(Subtask.all) { $0.id.eq($1.reminderID) }.join(Tagging.all) { r, _, t in r.id.eq(t.reminderID) }
        let left = tagged.join(left: Annotation.all) { _, _, t, a in a.id.eq(t.reminderID) }.join(left: Marker.all) { _, _, _, a, m in a.id.eq(m.reminderID) }
        #expect(try joins(left.query).suffix(2) == [#"LEFT JOIN "annotation""#, #"LEFT JOIN "marker""#])
        let right = tagged.join(right: Annotation.all) { _, _, t, a in a.id.eq(t.reminderID) }
        #expect(try joins(right.query).suffix(1) == [#"RIGHT JOIN "annotation""#])
        let full = tagged.join(full: Annotation.all) { _, _, t, a in a.id.eq(t.reminderID) }
        #expect(try joins(full.query).suffix(1) == [#"FULL JOIN "annotation""#])
    }

    @Test func `a count joins a select of three tables in every way`() throws {
        let three = Subtask.join(Tagging.all) { $0.reminderID.eq($1.reminderID) }.join(Annotation.all) { s, _, a in s.reminderID.eq(a.reminderID) }
        let rest = [#"JOIN "tagging""#, #"JOIN "annotation""#]
        #expect(try joins(Reminder.count().join(three) { r, s, t, a in r.id.eq(s.reminderID) && t.id.eq(a.id) }.query) == [#"JOIN "subtask""#] + rest)
        #expect(try joins(Reminder.count().join(left: three) { r, s, t, a in r.id.eq(s.reminderID) && t.id.eq(a.id) }.query) == [#"LEFT JOIN "subtask""#] + rest)
        #expect(try joins(Reminder.count().join(right: three) { r, s, t, a in r.id.eq(s.reminderID) && t.id.eq(a.id) }.query) == [#"RIGHT JOIN "subtask""#] + rest)
        #expect(try joins(Reminder.count().join(full: three) { r, s, t, a in r.id.eq(s.reminderID) && t.id.eq(a.id) }.query) == [#"FULL JOIN "subtask""#] + rest)
    }
}
