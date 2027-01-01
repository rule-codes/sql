import Cardinal
import ISO_9075_3
import SQL
import SQL_Macros
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `SQL.Paged Tests` {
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

    static func keyed(_ id: Int64, due: Int64) -> SQL.Row {
        SQL.Row(["id": .int(id), "due": .int(due), "id 2": .int(id)])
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

extension `SQL.Paged Tests` {
    @Test func `a page before a key goes down from it, in every form`() async throws {
        let recording = SQL.Recording()
        recording.script([Self.keyed(4, due: 6), Self.keyed(3, due: 5)])
        recording.script([SQL.Row(["due": .int(6), "id": .int(4)])])
        recording.script([Self.keyed(4, due: 6), Self.keyed(3, due: 5)])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            let whole = try Task.all.fetch.page(connection, before: 5, limit: 1)
            #expect(whole.page == SQL.Page(rows: [Task(id: 4, due: 6)], more: true))
            #expect(whole.next == 4)
            let dues = try Task.all.fetch.page(connection, select: { $0.due }, before: 5, limit: 1)
            #expect(dues.page == SQL.Page(rows: [6], more: false))
            let loaded = try Task.all.fetch.page(connection, before: 5, limit: 1, as: SQL.Loaded(Self.Loud.init(id:), SQL.Own(\Task.id)))
            #expect(loaded.page == SQL.Page(rows: [Self.Loud(id: 4)], more: true))
        }
        let rows = """
            SELECT "tasks"."id", "tasks"."due", "tasks"."id"
            FROM "tasks"
            WHERE (("tasks"."id") < ($1))
            ORDER BY "tasks"."id" DESC
            LIMIT 2
            """
        let dues = """
            SELECT "tasks"."due", "tasks"."id"
            FROM "tasks"
            WHERE (("tasks"."id") < ($1))
            ORDER BY "tasks"."id" DESC
            LIMIT 2
            """
        #expect(recording.executed.map(\.sql) == [rows, dues, rows])
    }

    @Test func `a page of a table without its default scope selects the table's columns, and starts the next`() async throws {
        let recording = SQL.Recording()
        recording.script([Self.keyed(1, due: 5), Self.keyed(2, due: 6)])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            let page = try Task.unscoped.fetch.page(connection, unique: { $0.id.asc() }, after: nil, limit: 1)
            #expect(page.rows == [Task(id: 1, due: 5)])
            #expect(page.next == 1)
        }
        #expect(
            recording.executed.map(\.sql) == [
                """
                SELECT "tasks"."id", "tasks"."due", "tasks"."id"
                FROM "tasks"
                ORDER BY "tasks"."id" ASC
                LIMIT 2
                """
            ]
        )
    }
}

extension `SQL.Paged Tests` {
    @Test func `a page of a statement with two joins orders by each of its tables`() async throws {
        let recording = SQL.Recording()
        recording.script([1, 2].map { SQL.Row(["id": .int($0), "id 2": .int($0), "list": .text("a"), "list 2": .text("b")]) })
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            let page = try Task.join(Mark.all) { $0.id.eq($1.task) }
                .join(Mark.all) { $0.id.eq($2.task) }
                .select { task, _, _ in task.id }
                .fetch.page(connection, unique: { ($0.id.asc(), $1.list.asc(), $2.list.asc()) }, after: nil, limit: 1)
            #expect(page.rows == [1])
            #expect(page.next.map { $0 == (1, "a", "b") } == true)
        }
    }

    @Test func `a page of groups after a group starts there by a condition on the groups`() async throws {
        let recording = SQL.Recording()
        recording.script([])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            _ = try Task.group(by: \.due).select { $0.due }.fetch.page(connection, unique: { $0.due.asc() }, after: 5, limit: 2).rows
        }
        #expect(
            recording.executed.map(\.sql) == [
                """
                SELECT "tasks"."due", "tasks"."due"
                FROM "tasks"
                GROUP BY "tasks"."due"
                HAVING (("tasks"."due") > ($1))
                ORDER BY "tasks"."due" ASC
                LIMIT 3
                """
            ]
        )
    }

    @Test func `a page ordered downwards goes down by its key too`() async throws {
        let recording = SQL.Recording()
        recording.script([])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            _ = try Task.all.fetch.page(connection, by: { $0.due.desc() }, after: nil, limit: 2).rows
        }
        #expect(recording.executed.map(\.sql).joined().hasSuffix("ORDER BY \"tasks\".\"due\" DESC, \"tasks\".\"id\" DESC\nLIMIT 3"))
    }
}

extension `SQL.Paged Tests` {
    @Table("notes")
    struct Note: Equatable, Sendable {
        let id: Int
        var due: Int?
    }

    @Test func `a page after a value takes the rows without one that stand last`() async throws {
        let recording = SQL.Recording()
        recording.script([])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            _ = try Note.all.fetch.page(connection, by: { $0.due.asc(nulls: .last) }, after: (5, 2), limit: 1).rows
        }
        #expect(
            recording.executed.map(\.sql) == [
                """
                SELECT "notes"."id", "notes"."due", "notes"."due", "notes"."id"
                FROM "notes"
                WHERE (((("notes"."due") >= ($1)) OR (("notes"."due") IS NULL)) AND (((("notes"."due") > ($2)) OR (("notes"."due") IS NULL)) OR (("notes"."id") > ($3))))
                ORDER BY "notes"."due" ASC NULLS LAST, "notes"."id" ASC
                LIMIT 2
                """
            ]
        )
    }

    @Test(arguments: [
        (SQL.Nulls.first, #"(1 = 1) AND ((("notes"."due") IS NOT NULL) OR (("notes"."id") > ($1)))"#, "ASC NULLS FIRST"),
        (.last, #"(("notes"."due") IS NULL) AND ((1 = 0) OR (("notes"."id") > ($1)))"#, "ASC NULLS LAST"),
    ])
    func `a page after a row without a value starts where the rows without one stand`(nulls: SQL.Nulls, condition: String, order: String) async throws {
        let recording = SQL.Recording()
        recording.script([])
        try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            _ = try Note.all.fetch.page(connection, by: { $0.due.asc(nulls: nulls) }, after: (nil, 2), limit: 1).rows
        }
        #expect(
            recording.executed.map(\.sql) == [
                """
                SELECT "notes"."id", "notes"."due", "notes"."due", "notes"."id"
                FROM "notes"
                WHERE (\(condition))
                ORDER BY "notes"."due" \(order), "notes"."id" ASC
                LIMIT 2
                """
            ]
        )
    }
}
