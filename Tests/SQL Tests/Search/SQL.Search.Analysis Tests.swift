import ISO_9075_3
import SQL_Test_Support
import Testing

@testable import SQL

@Suite struct `SQL.Search.Analysis Tests` {
    @Test func `a word of a few parts is found by each run of its parts`() {
        #expect(SQL.Search.Analysis.terms("Key-path.2") == ["key-path.2", "key", "path", "2", "key-path", "path.2"])
    }

    @Test func `a word of eight parts is found by each run of its parts, one of nine by each part`() {
        let eight = SQL.Search.Analysis.terms("a-b-c-d-e-f-g-h")
        #expect(eight.count == 36)
        #expect(eight.contains("b-c-d"))
        #expect(SQL.Search.Analysis.terms("a-b-c-d-e-f-g-h-1") == ["a-b-c-d-e-f-g-h-1", "a", "b", "c", "d", "e", "f", "g", "h", "1"])
    }

    @Test func `the grams of a term are its runs of three characters, with two spaces before it and one after`() {
        #expect(SQL.Search.Analysis.grams("abc") == ["  a", " ab", "abc", "bc "])
        #expect(SQL.Search.Analysis.grams("é") == ["  é", " é "])
        #expect(SQL.Search.Analysis.grams("") == ["   "])
    }

    @Test func `text without a letter or a number has no words`() {
        #expect(SQL.Search.Words("!! --") == nil)
        #expect(SQL.Search.Words("!! a")?.words == ["a"])
    }

    @Test func `the words of a search are sixteen at most, each once`() throws {
        let typed = (1...20).map { "w\($0) w\($0)" }.joined(separator: " ")
        #expect(try #require(SQL.Search.Words(typed)).words == (1...16).map { "w\($0)" })
    }

    @Test func `quotes keep the space between them inside one token`() {
        #expect(SQL.Search.Query.tokens(" a \"b c\"d  -\"e f\" \"g h") == ["a", "\"b c\"d", "-\"e f\"", "\"g h"])
    }

    @Test func `a text cut after a word keeps no space at its end`() throws {
        let query = try #require(SQL.Search.Query(String(repeating: "abc ", count: 100)))
        #expect(query.text.count == 255)
        #expect(query.text.hasSuffix(" abc"))
    }

    @Test(arguments: [(500, [500]), (501, [500, 1]), (1000, [500, 500])])
    func `keys are removed five hundred at a time`(count: Int, parts: [Int]) async throws {
        let recording = SQL.Recording()
        try await recording.write { connection throws(ISO.`9075`.`3`.Error) in
            try SQL.Search.Index("documents").remove(keys: (1...count).map(SQL.Search.Key.init(rawValue:)), on: connection)
        }
        let removed = recording.executed.map(\.sql).filter { $0.hasPrefix(#"DELETE FROM "documents" "#) }
        #expect(removed.map { $0.split(separator: ",").count } == parts)
        #expect(removed.last?.hasSuffix("\(count))") == true)
    }

    @Test func `the words of a document are stored five hundred at a time`() async throws {
        let recording = SQL.Recording()
        let text = (1...501).map { "w\($0)" }.joined(separator: " ")
        try await recording.write { connection throws(ISO.`9075`.`3`.Error) in
            try SQL.Search.Index("documents").store([SQL.Search.Document(key: 1, title: "a", text: text)], on: connection)
        }
        let stored = recording.executed.filter { $0.sql.hasPrefix(#"INSERT INTO "documents_words""#) }
        #expect(stored.map(\.values.count) == [500, 2])
    }

    @Test func `a document is stored with its words and the grams of its title, in place of the words it had`() async throws {
        let recording = SQL.Recording()
        let document = SQL.Search.Document(key: 7, title: " A  Ab ", secondary: "b", text: "c", priority: 2)
        try await recording.write { connection throws(ISO.`9075`.`3`.Error) in
            try SQL.Search.Index("documents").store([document], on: connection)
        }
        #expect(
            recording.executed.map(\.sql) == [
                #"INSERT INTO "documents" ("key", "title", "folded", "secondary", "body", "priority") VALUES (7, $1, $2, $3, $4, 2)"#
                    + #" ON CONFLICT ("key") DO UPDATE SET "title" = excluded."title", "folded" = excluded."folded", "#
                    + #""secondary" = excluded."secondary", "body" = excluded."body", "priority" = excluded."priority""#,
                #"DELETE FROM "documents_words" WHERE "key" IN (7)"#,
                #"INSERT INTO "documents_words" ("word", "key", "field") VALUES ($1, 7, 0), ($2, 7, 0), ($3, 7, 1), ($4, 7, 2)"#,
                #"INSERT INTO "documents_grams" ("gram", "term", "size") VALUES ($1, $2, 2), ($3, $4, 2), ($5, $6, 3), ($7, $8, 3), ($9, $10, 3)"#
                    + " ON CONFLICT DO NOTHING",
            ]
        )
        #expect(
            recording.executed.map(\.values) == [
                [.text(" A  Ab "), .text("a ab"), .text("b"), .text("c")],
                [],
                [.text("a"), .text("ab"), .text("b"), .text("c")],
                [
                    .text("  a"), .text("a"), .text(" a "), .text("a"),
                    .text("  a"), .text("ab"), .text(" ab"), .text("ab"), .text("ab "), .text("ab"),
                ],
            ]
        )
    }

    @Test func `merging leaves out a snippet of a shorter text and one of another text`() {
        let first = SQL.Search.Snippet(marked: "⟪ab⟫ cd")
        let merged = SQL.Search.Snippet(merging: [first, SQL.Search.Snippet(marked: "a⟪b⟫"), SQL.Search.Snippet(marked: "ab ⟪ce⟫")])
        #expect(merged == first)
    }
}
