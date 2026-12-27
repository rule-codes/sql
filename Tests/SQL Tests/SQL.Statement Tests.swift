import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Testing

@Suite struct `SQL.Statement Tests` {
    @Test func `a statement that states no bound of its own fetches by its query as it is`() async throws {
        let recording = SQL.Recording()
        recording.script([.init(["count": .int(1)])])
        let statement = SQL.Expression<Int>("SELECT 1")
        #expect(statement.query(maximum: 1) == statement.query)
        let rows = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try statement.fetch.all(connection, maximum: 1)
        }
        #expect(rows == [1])
        #expect(recording.executed.map(\.sql) == ["SELECT 1"])
    }

    @Test func `a newline is a line break in a fragment`() {
        #expect(ISO.`9075`.`2`.Fragment.newline == "\n")
    }

    @Test func `a collection of fragments takes the fragment of each expression, in order`() {
        let fragments = [ISO.`9075`.`2`.Fragment](SQL.Expression<Int>("1"), SQL.Expression<String>("'a'"))
        #expect(fragments == ["1", "'a'"])
    }
}

extension `SQL.Statement Tests` {
    private enum Refused: SQL.Failure, Equatable {
        case database(ISO.`9075`.`3`.Error)

        init(_ error: ISO.`9075`.`3`.Error) { self = .database(error) }
    }

    @Test func `a statement written into a fragment stands there without parentheses`() throws {
        let statement = Reminder.select(\.title)
        let fragment: ISO.`9075`.`2`.Fragment = "EXPLAIN \(statement)"
        #expect(try Numbered().render(fragment).sql == "EXPLAIN SELECT \"reminder\".\"title\"\nFROM \"reminder\"")
    }

    @Test func `a table is tested for rows by a statement in parentheses`() throws {
        #expect(try Numbered().render(Reminder.select(\.title).exists().fragment).sql == "EXISTS (\n  SELECT \"reminder\".\"title\"\n  FROM \"reminder\"\n)")
    }

    @Test func `a statement runs as the failure asked for`() async throws {
        let recording = SQL.Recording()
        try await recording.write(as: Refused.self) { connection throws(ISO.`9075`.`3`.Error) in
            do throws(Refused) {
                try Reminder.delete().execute(connection, as: Refused.self)
            } catch {
                throw .execution("\(error)")
            }
        }
        #expect(recording.executed.map(\.sql) == ["DELETE FROM \"reminder\""])
    }

    @Test func `rows stated as values and written over existing ones need no condition`() throws {
        let statement = Reminder.insert {
            $0.title
        } select: {
            SQL.Values<String> { "a" }
        } onConflictDoUpdate: {
            $0.title = $1.title
        }
        #expect(
            try Numbered().render(statement.query).sql == """
                INSERT INTO "reminder"
                ("title")
                VALUES ($1)
                ON CONFLICT DO UPDATE SET "title" = "excluded"."title"
                """
        )
    }
}

extension `SQL.Statement Tests` {
    @Test func `values without a row hold nothing, and values with one are tested in parentheses`() throws {
        #expect(try Numbered().render(SQL.Values<Int> { for number in [Int]() { number } }.exists().fragment).sql == "(1 = 0)")
        #expect(try Numbered().render(SQL.Values<Int> { 1 }.exists().fragment).sql == "EXISTS (\n  VALUES ($1)\n)")
    }
}
