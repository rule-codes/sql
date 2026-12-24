import Cardinal
import ISO_9075_3
import SQL
import SQL_Macros
import SQL_Test_Support
import Testing

@Suite(.timeLimit(.minutes(1))) struct `SQL.Paged Tests` {
    @Table("tasks")
    struct Task: Equatable, Sendable {
        let id: Int
        var due: Int
    }

    struct Loud: Equatable {
        let id: Int
    }

    static func row(_ id: Int64, due: Int64) -> SQL.Row {
        SQL.Row(["id": .int(id), "due": .int(due), "due 2": .int(due), "id 2": .int(id)])
    }

    static func refusal<Row, Start>(
        _ page: @Sendable (borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) -> SQL.Paged<Row, Start>
    ) async -> Bool {
        let recording = SQL.Recording()
        do throws(ISO.`9075`.`3`.Error) {
            _ = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in try page(connection).rows.count }
            return false
        } catch {
            guard case .binding = error else { return false }
            return recording.executed.isEmpty
        }
    }
}

extension `SQL.Paged Tests` {
    @Test func `a page gives the start of the next while more rows are left`() async throws {
        let recording = SQL.Recording()
        recording.script([Self.row(1, due: 5), Self.row(2, due: 5), Self.row(3, due: 5)])
        recording.script([Self.row(3, due: 5)])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            let first = try Task.all.fetch.page(connection, by: { $0.due.asc() }, after: nil, limit: 2)
            #expect(first.page == SQL.Page(rows: [Task(id: 1, due: 5), Task(id: 2, due: 5)], more: true))
            #expect(first.next.map { $0 == (5, 2) } == true)
            let second = try Task.all.fetch.page(connection, by: { $0.due.asc() }, after: first.next, limit: 2)
            #expect(second.page == SQL.Page(rows: [Task(id: 3, due: 5)], more: false))
            #expect(second.next == nil)
        }
    }

    @Test func `a page after a row starts in the index of its order`() async throws {
        let recording = SQL.Recording()
        recording.script([])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            _ = try Task.all.fetch.page(connection, by: { $0.due.asc() }, after: (5, 2), limit: 2).rows
        }
        let sql = recording.executed.map(\.sql).joined()
        #expect(sql.contains(#"WHERE ((("tasks"."due") >= ("#))
        #expect(sql.hasSuffix("ORDER BY \"tasks\".\"due\" ASC, \"tasks\".\"id\" ASC\nLIMIT 3"))
    }

    @Test func `a page loads the children of the rows it shows, from the same start`() async throws {
        let recording = SQL.Recording()
        recording.script([Self.row(3, due: 5), Self.row(4, due: 6)])
        let page = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try Task.all.fetch.page(connection, by: { $0.due.asc() }, after: (5, 2), limit: 1, as: SQL.Loaded(Self.Loud.init(id:), SQL.Own(\Task.id))).page
        }
        #expect(page == SQL.Page(rows: [Self.Loud(id: 3)], more: true))
    }
}

extension `SQL.Paged Tests` {
    @Table("marks")
    struct Mark {
        let list: String
        let task: Int
    }

    static var marked: SQL.Select<String, Task, Mark> {
        Task.join(Mark.all) { $0.id.eq($1.task) }.select { $1.list }
    }

    @Test func `a page of a stated statement with one join orders by both of its tables`() async throws {
        let recording = SQL.Recording()
        recording.script([SQL.Row(["list": .text("a"), "id": .int(1), "list 2": .text("a")]), SQL.Row(["list": .text("b"), "id": .int(1), "list 2": .text("b")])])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            let page = try Self.marked.fetch.page(connection, unique: { ($0.id.asc(), $1.list.asc()) }, after: nil, limit: 1)
            #expect(page.rows == ["a"])
            #expect(page.next.map { $0 == (1, "a") } == true)
        }
        #expect(recording.executed.map(\.sql).joined().hasSuffix("ORDER BY \"tasks\".\"id\" ASC, \"marks\".\"list\" ASC\nLIMIT 2"))
    }
}

extension `SQL.Paged Tests` {
    @Test func `a statement with an order of its own is refused before it runs`() async {
        #expect(await Self.refusal { connection throws(ISO.`9075`.`3`.Error) in try Task.order(by: \.due).fetch.page(connection, unique: { $0.id.asc() }, after: nil, limit: 2) })
        #expect(await Self.refusal { connection throws(ISO.`9075`.`3`.Error) in try Task.order(by: \.due).select { $0.due }.fetch.page(connection, unique: { $0.id.asc() }, after: nil, limit: 2) })
    }

    @Test func `a statement with a bound of its own is refused before it runs`() async {
        #expect(await Self.refusal { connection throws(ISO.`9075`.`3`.Error) in try Task.limit(9).fetch.page(connection, unique: { $0.id.asc() }, after: nil, limit: 2) })
        #expect(await Self.refusal { connection throws(ISO.`9075`.`3`.Error) in try Task.all.offset(9).fetch.page(connection, unique: { $0.id.asc() }, after: nil, limit: 2) })
    }

    @Test func `an empty answer has no next page`() async throws {
        let recording = SQL.Recording()
        recording.script([])
        let next = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in try Task.all.fetch.page(connection, before: nil, limit: 2).next }
        #expect(next == nil)
    }
}
