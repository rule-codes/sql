import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Table("seed_notes")
private struct SeedNote: Equatable {
    let id: Int
    var title: String
}

@Table("seed_links")
private struct SeedLink: Equatable {
    var from: Int
    var to: Int
}

@Table("seed_stamps")
struct Stamping {
    @Column(lazyInitializable: true) let at: Int
    var label: String
}

private func inserts(_ seeds: SQL.Seeds) throws -> [String] {
    try seeds.map { try Numbered().render($0.query).sql }
}

@Suite struct `SQL.Seeds Tests` {
    @Test func `neighbouring rows of one table share an insert, in the order written`() throws {
        let rendered = try inserts(
            SQL.Seeds {
                SeedNote(id: 1, title: "a")
                [SeedNote(id: 2, title: "b"), SeedNote(id: 3, title: "c")]
                SeedLink(from: 1, to: 2)
                [SeedLink(from: 2, to: 3)]
                SeedNote(id: 4, title: "d")
            }
        )
        #expect(
            rendered == [
                "INSERT INTO \"seed_notes\"\n(\"id\", \"title\")\nVALUES\n($1, $2), ($3, $4), ($5, $6)",
                "INSERT INTO \"seed_links\"\n(\"from\", \"to\")\nVALUES\n($1, $2), ($3, $4)",
                "INSERT INTO \"seed_notes\"\n(\"id\", \"title\")\nVALUES\n($1, $2)",
            ]
        )
    }

    @Test func `drafts leave the primary key to the engine`() throws {
        let rendered = try inserts(
            SQL.Seeds {
                SeedNote.Draft(title: "a")
                [SeedNote.Draft(title: "b")]
            }
        )
        let one = try #require(rendered.first)
        #expect(rendered.count == 1)
        #expect(one.contains("DEFAULT") || one.contains("NULL"))
    }

    @Test(arguments: [true, false])
    func `conditions and loops add the rows of the branch taken`(flag: Bool) throws {
        let rendered = try inserts(
            SQL.Seeds {
                for id in 1...2 {
                    SeedNote(id: id, title: "loop")
                }
                if flag {
                    SeedLink(from: 1, to: 1)
                }
                if flag {
                    SeedLink(from: 2, to: 2)
                } else {
                    SeedNote(id: 3, title: "else")
                }
                if #available(macOS 27, *) {
                    SeedLink(from: 3, to: 3)
                }
            }
        )
        let notes = "INSERT INTO \"seed_notes\"\n(\"id\", \"title\")\nVALUES\n"
        let links = "INSERT INTO \"seed_links\"\n(\"from\", \"to\")\nVALUES\n"
        #expect(
            rendered
                == (flag
                    ? [notes + "($1, $2), ($3, $4)", links + "($1, $2), ($3, $4), ($5, $6)"]
                    : [notes + "($1, $2), ($3, $4), ($5, $6)", links + "($1, $2)"])
        )
    }

    @Test func `drafts of a table without a key are written as they are`() throws {
        let rendered = try inserts(
            SQL.Seeds {
                Stamping.Draft(label: "a")
                [Stamping.Draft(label: "b")]
            }
        )
        #expect(rendered == ["INSERT INTO \"seed_stamps\"\n(\"at\", \"label\")\nVALUES\n(NULL, $1), (NULL, $2)"])
        let one = try Numbered().render(Stamping.insert { Stamping.Draft(label: "a") }.query).sql
        #expect(one.hasSuffix("(NULL, $1)"))
        let two = try Numbered().render(Stamping.insert { [Stamping.Draft(label: "a"), Stamping.Draft(label: "b")] }.query).sql
        #expect(two.hasSuffix("(NULL, $1), (NULL, $2)"))
    }
}
