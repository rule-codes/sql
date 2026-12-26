import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Table("pages")
private struct Page {
    let id: Int
    var text: String
}

private func render(_ expression: some SQL.Query.Expression) throws -> ISO.`9075`.`2`.Rendering {
    try Numbered().render(expression.fragment)
}

@Suite struct `SQL.Search.Engine Tests` {
    let column = SQL.Search.Column(\Page.Definition.text)
    let group = SQL.Search.Query.Group(words: ["a", "b"])
    let engine = SQL.Search.Engine(
        matching: { column, group in "match(\(column.reference), \(bind: group.words.joined(separator: "|")))" },
        requiring: { column, group in "require(\(column.reference), \(bind: group.words.joined(separator: "&")))" },
        ranking: { column, _ in "rank(\(column.reference))" },
        highlighting: { column, _, words in "highlight(\(column.reference), \(raw: words))" },
        containing: { text, needle in "contains(\(text), \(bind: needle))" },
        locating: { needle, text in "locate(\(needle), \(text))" },
        indexing: SQL.Search.Engine.Indexing(
            key: "BIGINT PRIMARY KEY",
            collation: "",
            columns: { _ in "" },
            stems: { _ in [] },
            stemmed: { index, _, word in "SELECT \"key\" FROM \(quote: index.stems) WHERE \"word\" = \(bind: word)" }
        )
    )

    @Test func `each question is put in the words of the engine`() throws {
        #expect(try render(engine.matches(column, group)).sql == #"match("pages"."text", $1)"#)
        #expect(try render(engine.matches(column, group)).values == [.text("a|b")])
        #expect(try render(engine.requires(column, group)).values == [.text("a&b")])
        #expect(try render(engine.requires(column, group)).sql == #"require("pages"."text", $1)"#)
        #expect(try render(engine.rank(column, group)).sql == #"rank("pages"."text")"#)
        #expect(try render(engine.snippet(column, group)).sql == #"highlight("pages"."text", 32)"#)
        #expect(try render(engine.contains(exactly: "x", in: Page.columns.text)).sql == #"contains("pages"."text", $1)"#)
        #expect(try render(engine.position(of: "x", in: Page.columns.text)).sql == #"locate($1, "pages"."text")"#)
    }

    @Test func `a literal is matched with its wildcards escaped`() throws {
        let rendering = try render(engine.holds(column, literal: #"50%_\"#))
        #expect(rendering.sql == #"(LOWER("pages"."text") LIKE LOWER($1) ESCAPE '\')"#)
        #expect(rendering.values == [.text(#"%50\%\_\\%"#)])
    }

    @Test func `a snippet of a literal marks it between its context`() throws {
        let rendering = try render(engine.snippet(column, literal: "word", context: 5))
        #expect(rendering.sql.contains(#"locate(LOWER($1), LOWER("pages"."text"))"#))
        #expect(rendering.sql.hasSuffix(" + 4, 5))"))
        #expect(rendering.values.contains(.text(String(SQL.Search.Snippet.open))))
        #expect(rendering.values.contains(.text(String(SQL.Search.Snippet.close))))
    }

    @Test func `any joins the words of every group`() throws {
        #expect(try #require(SQL.Search.Query("a or b c")).any?.words == ["a", "b", "c"])
        #expect(try #require(SQL.Search.Query("\"a b\"")).any == nil)
        #expect(try #require(SQL.Search.Query("!! a")).groups.map(\.words) == [["a"]])
    }

    @Test func `merging no snippets gives an empty one`() {
        #expect(SQL.Search.Snippet(merging: []).runs.isEmpty)
    }
}
