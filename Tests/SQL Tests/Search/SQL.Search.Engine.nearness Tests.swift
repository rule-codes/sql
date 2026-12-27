import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Testing

@Suite struct `SQL.Search.Engine.nearness Tests` {
    let index = SQL.Search.Index("documents")
    let engine = SQL.Search.Engine(
        matching: { _, _ in "TRUE" },
        requiring: { _, _ in "TRUE" },
        ranking: { _, _ in "0" },
        highlighting: { column, _, _ in "\(column.reference)" },
        containing: { _, _ in "TRUE" },
        locating: { _, _ in "0" },
        indexing: SQL.Search.Engine.Indexing(
            key: "BIGINT PRIMARY KEY",
            collation: "",
            columns: { _ in "" },
            stems: { index in ["CREATE TABLE \(quote: index.stems) (\"word\" TEXT)"] },
            stemmed: { index, _, word in "SELECT \"key\" FROM \(quote: index.stems) WHERE \"word\" = \(bind: word)" }
        )
    )

    static func held(_ key: Int64, _ title: String, words: Int64) -> SQL.Row {
        SQL.Row(["key": .int(key), "title": .text(title), "words": .int(words)])
    }

    @Test func `an index is created with its tables, then the stems of the engine`() async throws {
        let recording = SQL.Recording()
        try await recording.write { connection throws(ISO.`9075`.`3`.Error) in
            try engine.create(index, on: connection)
        }
        #expect(recording.executed.count == 5)
        #expect(recording.executed.first?.sql.hasPrefix(#"CREATE TABLE "documents" ("key" BIGINT PRIMARY KEY"#) == true)
        #expect(recording.executed.last?.sql == #"CREATE TABLE "documents_stems" ("word" TEXT)"#)
    }

    @Test func `an index without a name is one that the database judges`() {
        let schema = engine.schema(of: SQL.Search.Index("")).map(\.debugDescription)
        #expect(schema.first?.hasPrefix(#"CREATE TABLE "" ("key""#) == true)
        #expect(schema.contains { $0.hasPrefix(#"CREATE TABLE "_words" ("word""#) })
    }

    @Test(arguments: [Int64(2), 1])
    func `an answer says whether its first hit holds every word or some`(held: Int64) async throws {
        let recording = SQL.Recording()
        recording.script([Self.held(1, "a b", words: held)])
        let words = try #require(SQL.Search.Words("A b"))
        let answer = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try engine.answer(words, in: index, on: connection)
        }
        let hits = [SQL.Search.Hit(key: 1, title: "a b")]
        #expect(answer == (held == 2 ? .every(hits) : .some(hits)))
        #expect(answer.hits == hits)
        #expect(recording.executed.count == 1)
        let statement = try #require(recording.executed.first)
        #expect(statement.sql.contains(#"FROM "documents_words" WHERE "word" >="#))
        #expect(statement.values.contains(.text("b\u{10FFFF}")))
        for field in SQL.Search.Field.allCases {
            #expect(statement.sql.contains(#"SELECT 1, "key", \#(field.rawValue) FROM (SELECT "key" FROM "documents_stems" "#))
        }
    }

    @Test func `words no document holds are answered with the titles nearest to them`() async throws {
        let recording = SQL.Recording()
        recording.script([])
        recording.script([SQL.Row(["key": .int(2), "title": .text("store")])])
        let words = try #require(SQL.Search.Words("stroe"))
        let answer = try await recording.read { connection throws(ISO.`9075`.`3`.Error) in
            try engine.answer(words, in: index, limit: 3, on: connection)
        }
        #expect(answer == .nearest([SQL.Search.Hit(key: 2, title: "store")]))
        let statement = try #require(recording.executed.last)
        #expect(statement.sql.contains(#"FROM "documents_grams""#))
        #expect(statement.sql.hasSuffix("LIMIT 3"))
        #expect(statement.sql.contains(#"WHERE "likeness" >= 300"#))
    }
}
