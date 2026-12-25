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
