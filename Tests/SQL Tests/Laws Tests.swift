import ISO_9075_11
import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Migrations
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

private struct Kept: Sendable {
    var inserted: Int64 = 0
    var number: Int64 = 0
    var value: Int64 = 0
    var accounts: [Int64: Int64] = [:]
    var stuck = false
}

extension Kept {
    mutating func answer(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> [SQL.Row] {
        let sql = statement.sql
        let numbers = statement.values.compactMap { value in if case .int(let number) = value { number } else { nil } }
        if sql.contains(#""missing""#) { throw .execution("no such column") }
        if sql.hasPrefix(#"INSERT INTO "sql_execution_laws_rollbacks""#) { inserted += 1 }
        if sql.hasPrefix(#"SELECT COUNT(*) FROM "sql_execution_laws_rollbacks""#) { return [SQL.Row(["count": .int(inserted)])] }
        if sql.hasSuffix(#""number" = "number" + 1"#) { number += 1 }
        if sql.hasPrefix(#"SELECT "number""#) { return [SQL.Row(["number": .int(stuck ? 7 : number)])] }
        if sql.hasPrefix(#"UPDATE "sql_revision_laws_counter""#) { value = numbers.first ?? 0 }
        if sql.hasPrefix(#"SELECT "value""#) { return [SQL.Row(["value": .int(stuck ? 3 : value)])] }
        guard sql.contains(#""sql_hold_laws_accounts""#) else { return [] }
        if sql.hasPrefix("INSERT") { accounts = [1: numbers[1], 2: numbers[3]] }
        if sql.hasPrefix("UPDATE") {
            if numbers.count == 2 { accounts[numbers[1]] = numbers[0] } else { accounts[2] = -1 }
        }
        guard sql.hasPrefix("SELECT") else { return [] }
        return accounts.sorted { $0.key < $1.key }.filter { !sql.contains("WHERE") || $0.key == numbers.first }.map { id, taken in
            sql.hasPrefix(#"SELECT "sql_hold_laws_accounts"."id""#)
                ? SQL.Row(["id": .int(id), "taken": .int(taken)]) : SQL.Row(["taken": .int(taken)])
        }
    }
}

private func laws(_ violations: [Laws.Violation]) -> [String] {
    var laws: [String] = []
    for violation in violations {
        let law = [1, 2, 3, 5].reduce(violation.law) { $0.replacing(", \($1) at a time", with: "") }
        if !laws.contains(law) { laws.append(law) }
    }
    return laws
}

private let engine = SQL.Search.Engine(
    matching: { column, _ in "match(\(column.reference))" },
    requiring: { column, _ in "require(\(column.reference))" },
    ranking: { column, _ in "rank(\(column.reference))" },
    highlighting: { column, _, _ in "highlight(\(column.reference))" },
    containing: { text, _ in "contains(\(text))" },
    locating: { _, text in "locate(\(text))" },
    indexing: SQL.Search.Engine.Indexing(
        key: "BIGINT PRIMARY KEY",
        collation: "",
        columns: { _ in "" },
        stems: { _ in [] },
        stemmed: { index, _, word in "SELECT \"key\" FROM \(quote: index.stems) WHERE \"word\" = \(bind: word)" }
    )
)

@Suite(.hang) struct `Laws Tests` {
    static let read = [
        "a table counts its rows",
        "a table fetches every row it holds",
        "a filtered select fetches its one row",
        "a filtered select counts its rows",
        "a select of columns decodes each column, null included",
        "a select of one column fetches one value",
        "a join fetches each pair of rows",
        "the newest row of each group is the one whose order column is greatest",
        "the rows that go in are narrowed before they are ranked",
        "the newest rows count as rows",
        "a window function numbers the rows of each partition",
        "a compound select orders its rows by a result column",
        "a compound select gives no more rows than its limit",
        "a compound select within its bound returns every row",
        "a compound select past its bound is refused",
        "a fetch within its bound returns every row",
        "a fetch past its bound is refused",
        "an update returns what it changed",
        "a delete returns what it removed",
        "a delete leaves the other rows",
        "an execute reports the rows it changed",
        "a blob, an instant and a UUID come back as they were written",
        "an instant stored as whole seconds since the Unix epoch comes back at the start of its second",
        "an instant stored as timestamp text comes back as it was written",
        "a text ordered by its bytes stands where its bytes stand, whatever the language of the database",
        "a text contains % as a literal exactly where its characters appear in that order",
        "a text has the prefix % as a literal exactly where it starts with those characters",
        "a text contains _ as a literal exactly where its characters appear in that order",
        #"a text contains \ as a literal exactly where its characters appear in that order"#,
        "a text contains 50% as a literal exactly where its characters appear in that order",
        "a text has the prefix 50% as a literal exactly where it starts with those characters",
        "a text contains a_b as a literal exactly where its characters appear in that order",
        "a text has the prefix a_b as a literal exactly where it starts with those characters",
        #"a text contains x\y as a literal exactly where its characters appear in that order"#,
        #"a text has the prefix x\y as a literal exactly where it starts with those characters"#,
        "a text contains plain as a literal exactly where its characters appear in that order",
        "a text has the prefix plain as a literal exactly where it starts with those characters",
        #"a text contains %_\ as a literal exactly where its characters appear in that order"#,
        #"a text has the prefix %_\ as a literal exactly where it starts with those characters"#,
        "like matches with case",
        "like ignoring case matches either case",
        "a duplicate key is refused",
        "an ascending order shows the null rows last",
        "a descending order shows the null rows first",
        "an order by a bare column shows the null rows last",
        "an order by a key path shows the null rows last",
        "an ascending order shows the null rows first where it says so",
        "a descending order shows the null rows last where it says so",
        "a window ordered by a bare column numbers the null rows last",
        "a text aggregate ordered by a bare column adds the null rows last",
        "pages of rows equal in the ordered column share no row and skip none",
        "a descending order turns its pages the other way round, key included",
        "pages order by several columns, each in its own direction",
        "pages in ascending order show the null rows last",
        "pages in descending order show the null rows first",
        "pages show the null rows first where the order says so",
        "pages show the null rows last where the order says so",
        "a filter holds on every page",
        "pages order by the key alone",
        "pages order by the key alone, newest first",
        "a text key makes an order unique",
        "a key of several columns makes an order unique",
        "a key of several columns descends in each of them",
        "a table without a key turns in the unique order its caller states",
        "distinct values turn in the unique order their caller states",
        "groups turn in an order by their aggregate and their column",
        "the rows of a join turn in the unique order their caller states",
    ]

    static let written = [
        "a write whose body throws its own error rolls back every statement it ran",
        "a write whose second statement fails fails",
        "a write whose second statement fails rolls back the first",
        "a transaction whose body throws its own error rolls back",
        "a transaction whose statement fails comes back as the body's own error, carrying the database's",
        "a transaction whose statement fails rolls back the statements before it",
        "the revision laws run to the end",
        "a cardinal comes back as it was written",
        "a select that holds its rows answers them",
        "a select that holds its rows returns every row within its bound",
        "a select that holds its rows is bounded as any other",
        "takers that hold one row all commit",
        "a taker that waited for a held row reads it as the taker before left it, so none loses another's change",
        "a negative number is refused as a cardinal",
    ]

    @Test func `a recorded schema holds with the line endings of either system`() {
        let tables = [ISO.`9075`.`11`.Schema.Table(name: "a", columns: []), ISO.`9075`.`11`.Schema.Table(name: "b", columns: [])]
        let schema = ISO.`9075`.`11`.Schema(tables: tables)
        let windows = schema.description.split(separator: "\n", omittingEmptySubsequences: false).joined(separator: "\r\n")
        #expect(Laws.violations(of: schema, snapshot: schema.description) == [])
        #expect(Laws.violations(of: schema, snapshot: windows) == [])
    }

    @Test func `a violation says what the law expects and what was found`() {
        let violation = Laws.Violation(law: "a table counts its rows", expected: "3", actual: "0")
        #expect("\(violation)" == "a table counts its rows: expected 3, found 0")
    }

    @Test func `a database that keeps nothing breaks every law of a database`() async throws {
        let violations = try await Laws.violations(of: SQL.Recording())
        #expect(violations.count == 132)
        #expect(laws(violations) == Self.read + Self.written)
    }

    @Test func `a database that keeps what is written holds the laws of writing`() async throws {
        let database = Answering(Kept()) { kept, statement throws(ISO.`9075`.`3`.Error) in try kept.answer(statement) }
        #expect(laws(try await Laws.violations(of: database)) == Self.read)
    }

    @Test func `a database whose revision and rows never move breaks the laws of a revision`() async throws {
        let database = Answering(Kept(stuck: true)) { kept, statement throws(ISO.`9075`.`3`.Error) in try kept.answer(statement) }
        #expect(
            laws(try await Laws.violations(of: database)).filter { !Self.read.contains($0) } == [
                "a new revision table is at revision 0",
                "a write that moves the revision moves it by one",
                "a write that holds the revision leaves it",
                "a write that fails leaves the revision where it was",
                "writers that hold the revision queue, so none loses another's change",
                "a read after a write that moved the revision is read again",
                "a pinned pass of reads keeps the revision it read first",
            ]
        )
    }

    @Test(arguments: [
        ("value", ISO.`9075`.`2`.Value.text("0"), #"decoding("a count, not"#),
        ("value", .int(.max), #"decoding("a count that can go up by one, not 9223372036854775807")"#),
        ("number", .text("0"), #"decoding("a revision number, not"#),
    ])
    func `a counter that cannot be counted with ends the laws of a revision`(column: String, value: ISO.`9075`.`2`.Value, error: String) async throws {
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            if sql.hasPrefix("SELECT \"\(column)\"") { return [SQL.Row([column: value])] }
            return sql.hasPrefix(#"SELECT "number""#) ? [SQL.Row(["number": .int(0)])] : []
        }
        let ended = try await Laws.violations(of: database).first { $0.law == "the revision laws run to the end" }
        #expect(ended?.actual.contains(error) == true)
    }

    @Test func `a table that a database refuses ends the laws that need it`() async throws {
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            if ["sql_hold_laws", "sql_revision_laws"].contains(where: { sql.contains($0) }) { throw .execution("refused") }
            return []
        }
        let violations = try await Laws.violations(of: database)
        #expect(
            violations.suffix(2) == [
                Laws.Violation(law: "the revision laws run to the end", expected: "no error", actual: #"execution("refused")"#),
                Laws.Violation(law: "the laws of a held row run to the end", expected: "no error", actual: #"execution("refused")"#),
            ]
        )
    }

    @Test func `a database that refuses a second row of one key and answers too many rows holds those laws`() async throws {
        let database = Answering(0) { inserted, statement throws(ISO.`9075`.`3`.Error) in
            let sql = statement.sql
            if sql.hasPrefix(#"INSERT INTO "sql_execution_laws_samples""#) {
                inserted += 1
                if inserted == 2 { throw .diagnostic(ISO.`9075`.`3`.Diagnostic(state: .integrityConstraintViolation, message: "one key")) }
            }
            if sql.contains("UNION ALL") { return Array(repeating: SQL.Row(["label": .text("ada")]), count: 5) }
            guard sql.hasPrefix(#"SELECT "sql_execution_laws_tags"."id", "sql_execution_laws_tags"."sample""#), sql.hasSuffix("LIMIT 3") else { return [] }
            return Array(repeating: SQL.Row(["id": .int(1), "sample": .int(1), "label": .text("engine")]), count: 3)
        }
        let broken = Set(laws(try await Laws.violations(of: database)))
        for law in ["a duplicate key is refused", "a fetch past its bound is refused", "a compound select past its bound is refused"] {
            #expect(broken.allSatisfy { !$0.hasPrefix(law) })
        }
    }

    @Test func `an error of another kind breaks the laws that name the kind of error`() async throws {
        let database = Answering(0) { inserted, statement throws(ISO.`9075`.`3`.Error) in
            let sql = statement.sql
            if sql.hasPrefix(#"INSERT INTO "sql_execution_laws_samples""#) {
                inserted += 1
                if inserted == 2 { throw .execution("refused") }
            }
            if sql.hasSuffix("LIMIT 4") && sql.contains("UNION ALL") { throw .execution("refused") }
            if sql.hasPrefix(#"SELECT "sql_execution_laws_tags"."id""#) && sql.hasSuffix("LIMIT 3") { throw .execution("refused") }
            return []
        }
        let broken = Set(laws(try await Laws.violations(of: database)))
        #expect(
            broken.isSuperset(of: [
                "a duplicate key is refused as an integrity constraint violation",
                "a compound select past its bound is refused as a cardinality violation",
                "a fetch past its bound is refused as a cardinality violation",
            ])
        )
    }

    @Test func `a search that finds nothing breaks every law of a search`() async throws {
        #expect(
            laws(try await Laws.search(of: SQL.Recording(), engine: engine, create: "CREATE TABLE")) == [
                "every word matches",
                "either word of an OR group matches",
                "a stemmed form matches",
                "a required group matches as its match does",
                "an excluded word removes a row",
                "a literal matches in any case",
                "a snippet marks the match",
                "a literal snippet marks the literal in the text's case",
                "the better match ranks first",
                "exact containment keeps case",
                "a position counts from 1",
            ]
        )
    }

    @Test func `a snippet of the better match is read by its marks`() async throws {
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            sql.hasPrefix("SELECT highlight") ? [SQL.Row(["snippet": .text("A \u{27EA}Reducer\u{27EB} composes")])] : []
        }
        #expect(!laws(try await Laws.search(of: database, engine: engine, create: "CREATE TABLE")).contains("a snippet marks the match"))
    }

    @Test func `an index that finds nothing breaks the laws of an index`() async throws {
        #expect(
            laws(try await Laws.indexed(of: SQL.Recording(), engine: engine)) == [
                "the start of a title gives it first",
                "secur gives every document with security",
                "securi gives every document with security",
                "securit gives every document with security",
                "security gives every document with security",
                "a part of a title gives it first",
                "parts of a title give it first",
                "every word in any form, and only those documents",
                "words no document holds together match some documents",
                "only the last word matches by its start",
                "no document holds the word, so the nearest title is offered",
                "title, start of title, word of title, second field, text",
                "equal results go by priority, then by title",
                "a document stored again is found",
            ]
        )
    }

    @Test func `an index that finds one document for everything breaks the laws that name others`() async throws {
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            sql.contains(#"WITH "found""#) ? [SQL.Row(["key": .int(1), "title": .text("json"), "words": .int(1)])] : []
        }
        let broken = laws(try await Laws.indexed(of: database, engine: engine))
        #expect(broken.contains("the rarest word counts for most"))
        #expect(broken.contains("documents with some of the words match"))
        #expect(broken.contains("only the last word matches by its start"))
        #expect(broken.contains("nothing near is nothing"))
        #expect(broken.contains("a document stored again replaces what it held"))
        #expect(broken.contains("a removed document is gone"))
        #expect(!broken.contains("the start of a title gives it first"))
    }

    @Test func `a search is prompt when no table that grows is scanned, on SQLite's plan`() async throws {
        let scans = [
            "SCAN d", "SCAN sql_search_prompt_laws_words USING INDEX i", "SCAN sql_search_prompt_laws_stems",
            "SEARCH sql_search_prompt_laws USING AUTOMATIC COVERING INDEX (key=?)",
        ]
        let prompt = [
            "SCAN", "SCAN scored", "SCAN sql_search_prompt_laws_stems VIRTUAL TABLE INDEX 0:M1", "SEARCH d USING INTEGER PRIMARY KEY (rowid=?)",
            "SEARCH most USING AUTOMATIC COVERING INDEX (key=?)", "USE TEMP B-TREE FOR ORDER BY",
        ]
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            guard sql.hasPrefix("EXPLAIN QUERY PLAN WITH") else { return [] }
            return (scans + prompt).map { SQL.Row(["id": .int(1), "parent": .int(0), "notused": .int(0), "detail": .text($0)]) }
        }
        let violations = try await Laws.prompt(of: database, engine: engine, plan: .sqlite, documents: [], asking: ["ba"])
        #expect(violations.map(\.actual) == scans + scans)
        #expect(laws(violations) == ["ba is answered through the indexes among 0 documents"])
    }

    @Test func `a search is prompt when no table that grows is read whole, on PostgreSQL's plan`() async throws {
        let filter = "  Filter: (word >= 'ba'::text)"
        let condition = "  Index Cond: (word = 'ba'::text)"
        let nodes = [
            ["Limit  (cost=1.00..2.00 rows=1 width=1)"],
            ["  ->  Seq Scan on sql_search_prompt_laws_words  (cost=1.00..2.00 rows=1 width=1)", filter],
            ["  ->  Index Scan using i on sql_search_prompt_laws d  (cost=1.00..2.00 rows=1 width=1)", filter],
            ["  ->  Index Only Scan using i on sql_search_prompt_laws_words  (cost=1.00..2.00 rows=1 width=1)", filter],
            ["  ->  Index Scan using i on sql_search_prompt_laws d  (cost=1.00..2.00 rows=1 width=1)", condition, filter],
            ["  ->  Seq Scan on sql_search_prompt_laws_words  (cost=1.00..2.00 rows=1 width=1)"],
            ["  ->  Seq Scan on scored  (cost=1.00..2.00 rows=1 width=1)", filter],
            ["  ->  Sort on sql_search_prompt_laws  (cost=1.00..2.00 rows=1 width=1)", filter],
        ]
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            sql.hasPrefix(#"EXPLAIN WITH "found""#) ? nodes.joined().map { SQL.Row(["QUERY PLAN": .text($0)]) } : []
        }
        let violations = try await Laws.prompt(of: database, engine: engine, plan: .postgresql, documents: [], asking: ["ba"])
        #expect(violations.map(\.actual) == nodes[1...3].map { $0.joined(separator: "\n") })
    }

    @Test func `a plan that is not written as rows of text is an error`() async {
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            sql.hasPrefix("EXPLAIN") ? [SQL.Row(["QUERY PLAN": .bool(true)])] : []
        }
        await #expect(throws: ISO.`9075`.`3`.Error.self) {
            try await Laws.prompt(of: database, engine: engine, plan: .postgresql, documents: [], asking: ["ba"])
        }
    }

    @Test func `a search for nothing is a violation, and the searches after it are asked`() async throws {
        let database = SQL.Recording()
        let violations = try await Laws.prompt(of: database, engine: engine, plan: .sqlite, documents: [], asking: ["!", "ba"])
        #expect(violations == [Laws.Violation(law: "! asks for something", expected: "a word", actual: "none")])
        #expect(database.executed.filter { $0.sql.hasPrefix("EXPLAIN QUERY PLAN") }.count == 2)
    }

    @Test func `a search is asked among eight thousand documents, each with its own title`() async throws {
        let database = SQL.Recording()
        #expect(try await Laws.prompt(of: database, engine: engine, plan: .sqlite, asking: []) == [])
        let stored = database.executed.filter { $0.sql.hasPrefix(#"INSERT INTO "sql_search_prompt_laws" "#) }.flatMap(\.values)
        let titles = stride(from: 0, to: stored.count, by: 4).map { stored[$0] }
        #expect(titles.count == 8_000)
        #expect(Set(titles).count == 8_000)
        #expect(titles.prefix(2) == [.text("bababa"), .text("babake")])
        #expect(titles.last == .text("sutsutsut"))
    }

    @Test func `a database that observes nothing right breaks the laws of observation, and one that does holds them`() async throws {
        #expect(
            laws(try await Laws.violations(observing: Answering { _ in [] })) == [
                "a statement that does not exist fails",
                "an observation of a statement that changed rows counts them",
                "an observation of a statement that returned rows counts them",
                "an observation of a failed statement holds its failure, and only that one",
            ]
        )
        let database = Answering { (sql: String) throws(ISO.`9075`.`3`.Error) in
            if sql.contains("missing") { throw .execution("no such table") }
            return sql.hasPrefix("INSERT") || sql.hasSuffix(#"ORDER BY "id""#) ? [SQL.Row(["id": .int(1)]), SQL.Row(["id": .int(2)])] : []
        }
        #expect(try await Laws.violations(observing: database) == [])
    }

    @Test func `a migrator that is recorded installs, and one that is not or is refused breaks the law`() async throws {
        func violations(of answer: @escaping Answering<[ISO.`9075`.`2`.Value]>.Answer, schemas: [String] = ["a", "a"]) async throws -> [String] {
            let migrator = SQL.Migrator<Answering<[ISO.`9075`.`2`.Value]>>([SQL.Migration(name: "v1") { _ in }])
            var schemas = schemas
            return laws(
                try await Laws.violations(installing: migrator, on: Answering([], answer)) { _ in
                    ISO.`9075`.`11`.Schema(tables: [ISO.`9075`.`11`.Schema.Table(name: schemas.removeFirst(), columns: [])])
                }
            )
        }
        let recording: Answering<[ISO.`9075`.`2`.Value]>.Answer = { names, statement throws(ISO.`9075`.`3`.Error) in
            if statement.sql.hasPrefix("INSERT") { names += statement.values }
            return statement.sql.hasPrefix("SELECT") ? names.map { SQL.Row(["name": $0]) } : []
        }
        #expect(try await violations(of: recording) == [])
        #expect(try await violations(of: recording, schemas: ["a", "b"]) == ["a migrator installed twice leaves the schema as installed once"])
        #expect(try await violations(of: { _, _ in [] }) == ["an installed migrator has no migration pending"])
        #expect(try await violations(of: { _, _ throws(ISO.`9075`.`3`.Error) in throw .execution("refused") }) == ["a migrator installs"])
    }

    @Test func `a body that fails is told by its error`() async {
        #expect(await Laws.absent { () throws(ISO.`9075`.`3`.Error) in throw .execution("refused") })
        #expect(await !Laws.absent { () throws(ISO.`9075`.`3`.Error) in })
        #expect(await Laws.refusal { () throws(ISO.`9075`.`3`.Error) in throw .execution("refused") } == #"execution("refused")"#)
        #expect(await Laws.refusal { () throws(ISO.`9075`.`3`.Error) in } == "no refusal")
    }
}
