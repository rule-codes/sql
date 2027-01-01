import ISO_9075_2
import SQL
import SQL_Macros
import SQL_Test
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Test_Runner_Apple_Testing_Bridge
import Test_Runner_Inline_Snapshot
import Testing

enum `Values Tests` {}

extension `Values Tests` {
    @Suite(.snapshots(record: .missing), .hang)
    struct `VALUES statements` {
        @Test func `basics`() async {
            await snapshot(as: .sql) {
                SQL.Values {
                    (1, "Hello", true)
                }
            } matches: {
                """
                VALUES (1, 'Hello', TRUE)
                """
            }
        }

        @Test func `multiple rows`() async {
            await snapshot(as: .sql) {
                SQL.Values {
                    (1, "Hello", true)
                    (2, "Goodbye", false)
                }
            } matches: {
                """
                VALUES (1, 'Hello', TRUE), (2, 'Goodbye', FALSE)
                """
            }
        }

        @Test func `control flow`() async {
            let includeGoodbye = false
            await snapshot(as: .sql) {
                SQL.Values {
                    for n in 1...2 {
                        (n, "Hello")
                    }
                    if includeGoodbye {
                        (3, "Goodbye")
                    }
                }
            } matches: {
                """
                VALUES (1, 'Hello'), (2, 'Hello')
                """
            }
        }

        @Test func `single column`() async {
            await snapshot(as: .sql) {
                rows(
                    SQL.Values {
                        "Hello"
                        "Goodbye"
                    }
                )
            } matches: {
                """
                VALUES ('Hello'), ('Goodbye')
                """
            }
        }

        @Test func `union`() async {
            await snapshot(as: .sql) {
                SQL.Values {
                    (1, "Hello", true)
                }
                .union(
                    SQL.Values {
                        (2, "Goodbye", false)
                    }
                )
            } matches: {
                """
                VALUES (1, 'Hello', TRUE)
                  UNION
                VALUES (2, 'Goodbye', FALSE)
                """
            }
        }

        @Test func `select`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (1, "Hello", true)
                        (2, "Goodbye", false)
                    }
                )
                .where(\.2)
            } matches: {
                """
                SELECT "column1", "column2", "column3"
                FROM (
                  VALUES (1, 'Hello', TRUE), (2, 'Goodbye', FALSE)
                )
                WHERE ("column3")
                """
            }
        }

        @Test func `select closure`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (1, "Hello", true)
                        (2, "Goodbye", false)
                    }
                )
                .where { $2 }
            } matches: {
                """
                SELECT "column1", "column2", "column3"
                FROM (
                  VALUES (1, 'Hello', TRUE), (2, 'Goodbye', FALSE)
                )
                WHERE ("column3")
                """
            }
        }

        @Test func `select order`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (1, "Hello", true)
                        (2, "Goodbye", false)
                    }
                )
                .order { first, second, _ in (first.desc(), second) }
            } matches: {
                """
                SELECT "column1", "column2", "column3"
                FROM (
                  VALUES (1, 'Hello', TRUE), (2, 'Goodbye', FALSE)
                )
                ORDER BY "column1" DESC, "column2"
                """
            }
        }

        @Test func `select order key path`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (2, "Goodbye", false)
                        (1, "Hello", true)
                    }
                )
                .order(by: \.0)
            } matches: {
                """
                SELECT "column1", "column2", "column3"
                FROM (
                  VALUES (2, 'Goodbye', FALSE), (1, 'Hello', TRUE)
                )
                ORDER BY "column1"
                """
            }
        }

        @Test func `select single column`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    rows(
                        SQL.Values {
                            1
                            2
                        }
                    )
                )
            } matches: {
                """
                SELECT "column1"
                FROM (
                  VALUES (1), (2)
                )
                """
            }
        }

        @Test func `selection rows`() async {
            await snapshot(as: .sql) {
                SQL.Values {
                    HighScore.Columns(score: 100, player: "Blob")
                    HighScore.Columns(score: 50, player: "Blob Jr")
                }
            } matches: {
                """
                VALUES (100, 'Blob'), (50, 'Blob Jr')
                """
            }
        }

        @Test func `select selection rows`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        HighScore.Columns(score: 100, player: "Blob")
                        HighScore.Columns(score: 50, player: "Blob Jr")
                    }
                )
                .where { $0.player.eq("Blob") }
            } matches: {
                """
                SELECT "column1" AS "score", "column2" AS "player"
                FROM (
                  VALUES (100, 'Blob'), (50, 'Blob Jr')
                ) AS "highScore"
                WHERE (("player") = ('Blob'))
                """
            }
        }

        @Test func `mixed rows`() async {
            await snapshot(as: .sql) {
                SQL.Values {
                    (1, HighScore.Columns(score: 100, player: "Blob"), true)
                    (2, HighScore.Columns(score: 50, player: "Blob Jr"), false)
                }
            } matches: {
                """
                VALUES (1, 100, 'Blob', TRUE), (2, 50, 'Blob Jr', FALSE)
                """
            }
        }

        @Test func `select mixed rows`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (1, HighScore.Columns(score: 100, player: "Blob"), true)
                        (2, HighScore.Columns(score: 50, player: "Blob Jr"), false)
                    }
                )
                .where(\.2)
                .order(by: \.1.score)
            } matches: {
                """
                SELECT "column1", "column2" AS "score", "column3" AS "player", "column4"
                FROM (
                  VALUES (1, 100, 'Blob', TRUE), (2, 50, 'Blob Jr', FALSE)
                )
                WHERE ("column4")
                ORDER BY "score"
                """
            }
        }

        @Test func `a key path finds each field of a row inside a value`() throws {
            let values = SQL.Select(SQL.Values { (1, HighScore.Columns(score: 100, player: "Blob"), true) })
            let rows = "SELECT \"column1\", \"column2\" AS \"score\", \"column3\" AS \"player\", \"column4\"\nFROM (\n  VALUES ($1, $2, $3, $4)\n)\n"
            #expect(try Numbered().render(values.order(by: \.1.score).query).sql == rows + "ORDER BY \"score\"")
            #expect(try Numbered().render(values.order(by: \.1.player).query).sql == rows + "ORDER BY \"player\"")
        }

        @Test func `a key path that is no column makes a statement that fails`() {
            let values = SQL.Select(SQL.Values { (1, "Hello", true) }).order(by: \.1.count)
            #expect(throws: ISO.`9075`.`2`.Value.Failure("no column belongs to the key path of a value")) {
                try Numbered().render(values.query)
            }
            let inside = SQL.Select(SQL.Values { (1, Stamp(seconds: 1, rest: 2)) }).order(by: \.1.rest)
            #expect(throws: ISO.`9075`.`2`.Value.Failure.self) { try Numbered().render(inside.query) }
        }

        @Test func `a key path finds a value that stands behind smaller ones`() throws {
            let values = SQL.Select(SQL.Values { (true, 2, false, 4, "e") })
            #expect(try Numbered().render(values.order(by: \.1).query).sql.hasSuffix("ORDER BY \"column2\""))
            #expect(try Numbered().render(values.order(by: \.3).query).sql.hasSuffix("ORDER BY \"column4\""))
            #expect(try Numbered().render(values.order(by: \.4).query).sql.hasSuffix("ORDER BY \"column5\""))
        }

        @Test func `a condition names a selected value that stands after one of several columns`() throws {
            let select = SQL.Select(HighScore.Columns(score: 100, player: "Blob"), 7, 8)
            let found = select.where { _, seven, _ in seven.eq(9) }
            let rendering = try Numbered().render(found.query)
            #expect(rendering.sql == "SELECT $1 AS \"score\", $2 AS \"player\", $3, $4\nWHERE (($5) = ($6))")
            #expect(rendering.values == [.int(100), .text("Blob"), .int(7), .int(8), .int(7), .int(9)])
        }

        @Test func `a condition on one column of a selected value that has several makes a statement that fails`() {
            let select = SQL.Select(7, HighScore.Columns(score: 100, player: "Blob"))
            let found = select.where { _, highScore in highScore.score.eq(100) }
            #expect(throws: ISO.`9075`.`2`.Value.Failure.self) { try Numbered().render(found.query) }
        }

        @Test func `select mixed rows positional`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (1, HighScore.Columns(score: 100, player: "Blob"), true)
                        (2, HighScore.Columns(score: 50, player: "Blob Jr"), false)
                    }
                )
                .where { _, _, flag in flag }
                .order { _, highScore, _ in highScore.player }
            } matches: {
                """
                SELECT "column1", "column2" AS "score", "column3" AS "player", "column4"
                FROM (
                  VALUES (1, 100, 'Blob', TRUE), (2, 50, 'Blob Jr', FALSE)
                )
                WHERE ("column4")
                ORDER BY "player"
                """
            }
        }

        @Test func `select mixed rows multi key order`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (1, HighScore.Columns(score: 100, player: "Blob"), true)
                        (2, HighScore.Columns(score: 50, player: "Blob Jr"), false)
                    }
                )
                .order { _, highScore, _ in highScore }
            } matches: {
                """
                SELECT "column1", "column2" AS "score", "column3" AS "player", "column4"
                FROM (
                  VALUES (1, 100, 'Blob', TRUE), (2, 50, 'Blob Jr', FALSE)
                )
                ORDER BY "score", "player"
                """
            }
        }

        @Test func `select control flow selection rows`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        for score in [100, 50] {
                            HighScore.Columns(score: score, player: "Blob \(score)")
                        }
                    }
                )
            } matches: {
                """
                SELECT "column1" AS "score", "column2" AS "player"
                FROM (
                  VALUES (100, 'Blob 100'), (50, 'Blob 50')
                ) AS "highScore"
                """
            }
        }

        @Test func `selection common table expression`() async {
            await snapshot(as: .sql) {
                SQL.With {
                    SQL.Select(
                        SQL.Values {
                            HighScore.Columns(score: 100, player: "Blob")
                            HighScore.Columns(score: 50, player: "Blob Jr")
                        }
                    )
                } query: {
                    HighScore.all
                }
            } matches: {
                """
                WITH "highScore" AS (
                  SELECT "column1" AS "score", "column2" AS "player"
                  FROM (
                    VALUES (100, 'Blob'), (50, 'Blob Jr')
                  ) AS "highScore"
                )
                SELECT "highScore"."score", "highScore"."player"
                FROM "highScore"
                """
            }
        }

        @Test func `insert select`() async {
            await snapshot(as: .sql) {
                Tag.insert {
                    $0.title
                } select: {
                    SQL.Select(SQL.Values { "vacation" })
                }
            } matches: {
                """
                INSERT INTO "tags"
                ("title")
                SELECT "column1"
                FROM (
                  VALUES ('vacation')
                )
                """
            }
        }

        @Test func `select order positional`() async {
            await snapshot(as: .sql) {
                SQL.Select(
                    SQL.Values {
                        (2, "Goodbye", false)
                        (1, "Hello", true)
                    }
                )
                .order { first, _, _ in first }
            } matches: {
                """
                SELECT "column1", "column2", "column3"
                FROM (
                  VALUES (2, 'Goodbye', FALSE), (1, 'Hello', TRUE)
                )
                ORDER BY "column1"
                """
            }
        }
    }
}

private struct Stamp: SQL.Query.Representable, SQL.Query.Bindable, SQL.Query.Decodable {
    typealias QueryValue = Self
    let seconds: Int
    let rest: Int

    init(seconds: Int, rest: Int) {
        self.seconds = seconds
        self.rest = rest
    }

    init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(seconds: try Int(decoder: &decoder), rest: 0)
    }

    var parameter: ISO.`9075`.`2`.Value { seconds.parameter }
}

@Table
private struct Player {
    var name = ""
    var highScore: HighScore = HighScore(score: 0, player: "")
}

@Selection
private struct HighScore {
    let score: Int
    let player: String
}

@Table("tags")
private struct Tag {
    let id: Int
    var title = ""
}

private func rows<each V: SQL.Query.Representable, S: SQL.Statement<(repeat each V)>>(_ statement: S) -> S {
    statement
}
