import SQL
import Testing

@Suite struct `SQL.Search Tests` {
    @Test func `a key is read from its text and gives back its number`() throws {
        let key = try #require(SQL.Search.Key("12"))
        #expect(key == 12)
        #expect(Int(key) == 12)
        #expect(SQL.Search.Key("twelve") == nil)
    }

    @Test func `each word is a group`() throws {
        let query = try #require(SQL.Search.Query("composable  architecture"))
        #expect(query.groups.map(\.words) == [["composable"], ["architecture"]])
        #expect(query.text == "composable architecture")
    }

    @Test func `OR joins two words into one group`() throws {
        let query = try #require(SQL.Search.Query("reducer or store effect"))
        #expect(query.groups.map(\.words) == [["reducer", "store"], ["effect"]])
    }

    @Test func `a leading OR is a word to drop`() {
        #expect(SQL.Search.Query("or") == nil)
    }

    @Test func `quoted text is a literal and keeps its spaces`() throws {
        let query = try #require(SQL.Search.Query("\"Store.of(\" scope"))
        #expect(query.literals == ["Store.of("])
        #expect(query.groups.map(\.words) == [["scope"]])
    }

    @Test func `a leading minus excludes`() throws {
        let query = try #require(SQL.Search.Query("reducer -testing -\"store\""))
        #expect(query.exclusion?.words == ["testing", "store"])
        #expect(query.groups.map(\.words) == [["reducer"]])
    }

    @Test func `punctuation around a word is dropped`() throws {
        let query = try #require(SQL.Search.Query("(@Dependency), key-path!"))
        #expect(query.groups.map(\.words) == [["Dependency"], ["key-path"]])
        #expect(query.capitalized == ["Dependency"])
    }

    @Test func `nothing to match is no query`() {
        #expect(SQL.Search.Query("   ") == nil)
        #expect(SQL.Search.Query("-only") == nil)
        #expect(SQL.Search.Query("!!") == nil)
    }

    @Test func `the text is bounded`() throws {
        let query = try #require(SQL.Search.Query(String(repeating: "a ", count: 1000)))
        #expect(query.text.count <= SQL.Search.Query.longest)
    }

    @Test func `a snippet reads its marks`() {
        let snippet = SQL.Search.Snippet(marked: "the ⟪Store⟫ runs ⟪effects⟫")
        #expect(snippet.text == "the Store runs effects")
        #expect(snippet.highlighted == ["Store", "effects"])
        #expect(snippet.runs.count == 4)
    }

    @Test func `adjacent marks merge`() {
        let snippet = SQL.Search.Snippet(marked: "⟪a⟫⟪b⟫ c")
        #expect(snippet.runs == [.init(text: "ab", highlighted: true), .init(text: " c", highlighted: false)])
    }
}

extension `SQL.Search Tests` {
    @Test func `merging snippets unites the highlights of the same text`() {
        let merged = SQL.Search.Snippet(merging: [
            SQL.Search.Snippet(marked: "the ⟪Store⟫ runs effects"),
            SQL.Search.Snippet(marked: "the Store runs ⟪effects⟫"),
            SQL.Search.Snippet(marked: "⟪another⟫ text"),
        ])
        #expect(merged.text == "the Store runs effects")
        #expect(merged.highlighted == ["Store", "effects"])
    }

    @Test func `merging snippets joins highlights that overlap or touch`() {
        let merged = SQL.Search.Snippet(merging: [
            SQL.Search.Snippet(marked: "a ⟪bé⟫c d"),
            SQL.Search.Snippet(marked: "a b⟪éc⟫ d"),
            SQL.Search.Snippet(marked: "a béc⟪ ⟫d"),
        ])
        #expect(
            merged.runs == [
                .init(text: "a ", highlighted: false),
                .init(text: "béc ", highlighted: true),
                .init(text: "d", highlighted: false),
            ]
        )
    }

    @Test func `merging keeps a combining mark that begins a run`() {
        let snippet = SQL.Search.Snippet(runs: [
            .init(text: "e", highlighted: false),
            .init(text: "\u{301}a", highlighted: true),
        ])
        #expect(SQL.Search.Snippet(merging: [snippet, snippet]) == snippet)
    }
}

extension `SQL.Search Tests` {
    @Test func `a snippet's marked text reads back as the snippet`() {
        let snippet = SQL.Search.Snippet(marked: "a ⟪b⟫ c")
        #expect(snippet.marked == "a ⟪b⟫ c")
        #expect(SQL.Search.Snippet(marked: snippet.marked) == snippet)
    }
}
