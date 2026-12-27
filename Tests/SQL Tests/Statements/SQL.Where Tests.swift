import ISO_9075_2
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

extension `SQL.Where Tests` {
    struct Asked {
        let name: Memo.Name?
        let state: Memo.State?
        let limit: Int
    }

    func rows(_ asked: Asked) -> SQL.Where<Memo.Record> {
        #matching(asked, Memo.Record.self, \.name, \.state, \.limit, except: \.limit)
    }

    @Test func `a field that is there is held to its column in the stored form`() {
        let rows = rows(Asked(name: .init(text: "One"), state: .closed, limit: 3))
        #expect(rows.query == Memo.Record.where { $0.name.eq("one") }.where { $0.state.eq("closed") }.query)
    }

    @Test func `a field that is absent asks nothing`() {
        #expect(rows(Asked(name: nil, state: nil, limit: 3)).query == Memo.Record.all.query)
        #expect(rows(Asked(name: nil, state: .open, limit: 3)).query == Memo.Record.where { $0.state.eq("open") }.query)
    }

    struct Staged {
        let name: Memo.Name?
        let state: Memo.State?
    }

    @Test func `a question in two parts holds each field in one of them`() {
        let asked = Staged(name: .init(text: "One"), state: .closed)
        let parts = #matching(asked, Memo.Record.self, \.name, \.state, then: \.state)
        #expect(parts.first.query == Memo.Record.where { $0.name.eq("one") }.query)
        #expect(parts.then.query == Memo.Record.where { $0.state.eq("closed") }.query)
        #expect(#matching(asked, Memo.Record.self, \.name, \.state).query == (parts.first + parts.then).query)
    }
}

struct Remark: Equatable {
    let note: String?
}

extension `SQL.Where Tests` {
    @Table("remarks")
    @Mapped(Remark.self)
    struct Kept {
        let note: String?
    }

    @Test func `an optional field that is asked holds its column, and one that is absent asks nothing`() {
        let note: String? = "a"
        #expect(Kept.fields.note.rows(holding: note, in: Kept.columns.note).query == Kept.where { $0.note.eq("a") }.query)
        #expect(Kept.fields.note.rows(holding: String?.none, in: Kept.columns.note).query == Kept.all.query)
    }
}

@Table("leaves")
private struct Leaf {
    let id: Int
    var hidden = false
}

extension Leaf {
    fileprivate static let all = Self.where { !$0.hidden }
}

extension `SQL.Where Tests` {
    @Test func `a filter by a key path is added to those a statement has`() throws {
        #expect(try sql(Reminder.where { $0.id > 1 }.where(\.isCompleted)).hasSuffix("WHERE ((\"reminder\".\"id\") > ($1)) AND (\"reminder\".\"isCompleted\")"))
    }

    @Test func `a filter without a condition leaves the other as it is`() {
        let one = Reminder.where { $0.id.eq(1) }
        let every = SQL.Where<Reminder>()
        #expect((every && one).query == one.query)
        #expect((one && every).query == one.query)
        #expect((every || one).query == one.query)
        #expect((one || every).query == one.query)
    }

    @Test func `no rows and a filter are no rows, no rows or a filter are those of the filter`() {
        let one = Reminder.where { $0.id.eq(1) }
        let none = Reminder.none.where { $0.id.eq(2) }
        #expect((none && one).delete().query.isEmpty)
        #expect((one && none).delete().query.isEmpty)
        #expect((none || one).query == one.query)
        #expect((one || none).query == one.query)
    }

    @Test func `a write keeps to the rows of its table's own filter, unless it is unscoped`() throws {
        let one = SQL.Where<Leaf>().where { $0.id.eq(1) }
        let every = Leaf.unscoped.where { $0.id.eq(1) }
        let scoped = "WHERE (NOT (\"leaves\".\"hidden\")) AND ((\"leaves\".\"id\") = ($1))"
        #expect(try sql(one.delete()) == "DELETE FROM \"leaves\"\n\(scoped)")
        #expect(try sql(every.delete()) == "DELETE FROM \"leaves\"\nWHERE ((\"leaves\".\"id\") = ($1))")
        #expect(try sql(one.update { $0.hidden = true }).hasSuffix("WHERE (NOT (\"leaves\".\"hidden\")) AND ((\"leaves\".\"id\") = ($2))"))
        #expect(try sql(every.update { $0.hidden = true }).hasSuffix("= $1\nWHERE ((\"leaves\".\"id\") = ($2))"))
    }
}
