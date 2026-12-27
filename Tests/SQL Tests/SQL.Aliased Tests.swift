import Foundation
import ISO_9075_2
import SQL
import SQL_Macros
import SQL_Test_Support
import Testing

private enum Other: SQL.Alias {}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

private struct Tone: SQL.Query.Expression {
    typealias QueryValue = Int
    var fragment: ISO.`9075`.`2`.Fragment { "tone" }
}

@Suite struct `SQL.Aliased Tests` {
    @Test func `a select is read again under a second name, in each of its clauses`() throws {
        let statement = Reminder.select(\.title)
            .join(Subtask.all) { $0.id.eq($1.reminderID) }
            .where { reminder, _ in reminder.isCompleted }
            .group { reminder, _ in reminder.title }
            .having { reminder, _ in reminder.id > 1 }
            .order { reminder, _ in reminder.id }
            .limit { reminder, _ in reminder.id }
            .offset { reminder, _ in reminder.id }
            .as(Other.self)
        #expect(
            try sql(statement) == """
                SELECT "other"."title"
                FROM "reminder" AS "other"
                JOIN "subtask" ON ("other"."id") = ("subtask"."reminderID")
                WHERE ("other"."isCompleted")
                GROUP BY "other"."title"
                HAVING (("other"."id") > ($1))
                ORDER BY "other"."id"
                LIMIT "other"."id" OFFSET "other"."id"
                """
        )
    }

    @Test func `an alias selects every row of its table`() throws {
        #expect(try sql(Reminder.as(Other.self).all) == "SELECT \"other\".\"id\", \"other\".\"title\", \"other\".\"isCompleted\"\nFROM \"reminder\" AS \"other\"")
        #expect(try sql(Reminder.as(Other.self).find(1)).hasSuffix("WHERE ((\"other\".\"id\") IN (($1)))"))
    }

    @Test func `an aliased value is written, bound and read as the value`() throws {
        typealias Named = SQL.Aliased<Int, Other>
        let value = Named(output: 7)
        #expect(value.output == 7)
        #expect(value.parameter == .int(7))
        #expect(try Numbered().render(value.fragment).values == [.int(7)])
        #expect(value._allFragments.count == 1)
        #expect(Named._columnWidth == 1)
        var row = SQL.Query.Decoding.Row(row: SQL.Row(["value": .int(8)]))
        #expect(try Named(decoder: &row).output == 8)
    }

    @Test func `an aliased draft is made from its aliased row`() {
        let row = SQL.Aliased<Reminder, Other>(output: Reminder(id: 3, title: "a"))
        let draft = SQL.Aliased<Reminder.Draft, Other>(row)
        #expect(draft.output.title == "a")
        #expect(draft.output.id == 3)
    }

    @Test func `an aliased selection has the columns of its selection`() throws {
        let columns = Lens.Columns(maker: "a", focal: 35)
        let named = SQL.Aliased<Lens, Other>.Selection(columns)
        #expect(try named.all.map { try Numbered().render($0).values } == [[.text("a")], [.int(35)]])
        #expect(type(of: named)._columnWidth == 2)
        #expect(named._allFragments.count == 2)
    }

    @Test func `a select from another source keeps it under a second name`() throws {
        var statement = Reminder.select(\.title)
        statement.tableReference = "\(Reminder.self)"
        #expect(try sql(statement.as(Other.self)) == "SELECT \"other\".\"title\"\nFROM \"other\" AS \"other\"")
    }

    @Test func `the columns of an aliased, an optional and a grouped row render the row's values`() throws {
        let kit = Kit(id: 1, name: "a", set: Frameset(lens: Lens(maker: "b", focal: 35), extra: nil, count: 2), spare: nil)
        let row = SQL.Aliased<Kit, Other>(output: kit)
        let columns = SQL.Aliased<Kit, Other>.Definition.all
        #expect(try columns.map { try Numbered().render($0.render(row)).sql } == ["$1", "$1", "$1", "$1", "NULL", "NULL", "$1", "NULL", "NULL", "NULL", "NULL", "NULL"])
        #expect(columns.map { $0.isNull(row) } == [false, false, false, false, true, true, false, true, true, true, true, true])
        let optional = Kit?.Definition.all
        #expect(optional.map { $0.isNull(kit) } == columns.map { $0.isNull(row) })
        #expect(optional.allSatisfy { $0.isNull(nil) })
        #expect(SQL.Aliased<Kit, Other>.columns.primaryKey._names == ["id"])
    }

    @Test func `an aliased value is coded as the value`() throws {
        typealias Named = SQL.Aliased<Int, Other>
        let data = try JSONEncoder().encode(Named(output: 7))
        #expect(String(decoding: data, as: UTF8.self) == "7")
        #expect(try JSONDecoder().decode(Named.self, from: data) == Named(output: 7))
    }
}

extension `SQL.Aliased Tests` {
    @Test func `an aliased value that its coder refuses is refused with the value's own error`() {
        typealias Named = SQL.Aliased<Double, Other>
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(Named.self, from: Data(#""text""#.utf8)) }
        let error = #expect(throws: EncodingError.self) { try JSONEncoder().encode(Named(output: .infinity)) }
        guard case .invalidValue(let value, _) = error else {
            Issue.record("thrown: \(String(describing: error))")
            return
        }
        #expect(value as? Double == .infinity)
    }

    @Test func `an update of a table under a second name states both names`() throws {
        let rendered = try sql(SQL.Aliased<Reminder, Other>.update { $0.title = "a" })
        #expect(rendered == "UPDATE \"reminder\" AS \"other\"\nSET \"title\" = $1")
    }
}
