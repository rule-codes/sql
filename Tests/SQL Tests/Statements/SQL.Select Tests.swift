import ISO_9075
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

private func joins(_ fragment: ISO.`9075`.Fragment) throws(ISO.`9075`.Value.Failure) -> [String] {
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

}
