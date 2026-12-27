import ISO_9075_2
import SQL
import SQL_Macros
import Testing

private enum Other: SQL.Alias {}

@Selection
private struct Heading {
    let title: String
}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `Empty Statement Tests` {
    @Test func `a write of no rows is no statement`() {
        #expect(Reminder.none.delete().query.isEmpty)
        #expect(Reminder.none.update { $0.isCompleted = true }.query.isEmpty)
        #expect(Reminder.all.update { _ in }.query.isEmpty)
        #expect(Reminder.insert { [Reminder.Draft]() }.query.isEmpty)
        #expect(
            Reminder.insert {
                $0.title
            } select: {
                Reminder.none.select(\.title)
            }.query.isEmpty
        )
    }

    @Test func `a common table expression of no rows leaves no statement`() {
        let statement = SQL.With {
            Reminder.none.select { Heading.Columns(title: $0.title) }
        } query: {
            Heading.all
        }
        #expect(statement.query.isEmpty)
        let named = SQL.With {
            Reminder.select { Heading.Columns(title: $0.title) }
        } query: {
            Heading.none
        }
        #expect(named.query.isEmpty)
    }

    @Test func `a limit that a statement has is kept when it is read up to a maximum`() throws {
        let titles = Reminder.select(\.title)
        #expect(try sql(titles.union(titles).limit(1)) == Numbered().render(titles.union(titles).limit(1).query(maximum: 5)).sql)
        #expect(try Numbered().render(titles.union(titles).query(maximum: 5)).sql.hasSuffix("LIMIT 6"))
        #expect(try sql(titles.limit(1)) == Numbered().render(titles.limit(1).query(maximum: 5)).sql)
        #expect(try Numbered().render(titles.query(maximum: 5)).sql.hasSuffix("LIMIT 6"))
        let values = SQL.Select(SQL.Values { (1, "a") })
        #expect(values.query(maximum: 5) == values.query)
    }

    @Test func `no offset leaves a select as it is`() throws {
        #expect(try sql(Reminder.limit(1).offset(Int?.none)) == sql(Reminder.limit(1)))
    }

    @Test func `the newest rows of a table under another name are read from it under that name`() throws {
        let newest = try sql(Reminder.as(Other.self).newest(per: { $0.title }, by: { $0.id }))
        #expect(newest.contains("FROM (SELECT "))
        #expect(!newest.contains(") AS \"reminder\""))
    }
}
