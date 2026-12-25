import ISO_9075_2
import Order
import SQL
import SQL_Macros
import Testing

@Table
struct Reminder {
    let id: Int
    var title = ""
    var isCompleted = false
}

struct Numbered: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "$\(position)" }
}

enum `SQL Tests` {}

extension `SQL Tests` {
    @Suite struct `Rendering statements` {
        @Test func `a filtered select binds its values`() throws {
            let rendering = try Numbered().render(Reminder.where { $0.isCompleted.eq(true) }.select(\.title).query)
            #expect(
                rendering
                    == ISO.`9075`.`2`.Rendering(
                        sql: """
                            SELECT "reminder"."title"
                            FROM "reminder"
                            WHERE (("reminder"."isCompleted") = ($1))
                            """,
                        values: [.bool(true)]
                    )
            )
        }

        @Test func `substr casts its offset and length to INTEGER, which a bound integer is not on PostgreSQL`() throws {
            let rendering = try Numbered().render(Reminder.select { $0.title.substr($0.title.length() + 1, 2) }.query)
            #expect(rendering.sql.hasPrefix(#"SELECT substr("reminder"."title", CAST((length("reminder"."title")) + ($1) AS INTEGER), CAST($2 AS INTEGER))"#))
            #expect(rendering.values == [.int(1), .int(2)])
        }

        @Test func `hasSuffix compares the last characters, counted from the length, and binds the suffix`() throws {
            let rendering = try Numbered().render(Reminder.where { $0.title.hasSuffix(" Store") }.select(\.id).query)
            #expect(rendering.values == [.int(6), .int(5), .text(" Store")])
            #expect(rendering.sql.contains(#"substr("reminder"."title", CAST((length("reminder"."title")) - ($2) AS INTEGER))"#))
        }

        @Test func `an insert binds each given column of its draft`() throws {
            let rendering = try Numbered().render(Reminder.insert { Reminder.Draft(title: "Groceries") }.query)
            #expect(rendering.values == [.text("Groceries"), .bool(false)])
            #expect(rendering.sql.hasPrefix(#"INSERT INTO "reminder""#))
        }
    }
}

extension `SQL Tests` {
    @Suite struct `Membership in a list` {
        @Test func `in binds each element`() throws {
            let rendering = try Numbered().render(Reminder.where { $0.id.in([1, 2]) }.select(\.title).query)
            #expect(rendering.sql.hasSuffix(#"WHERE (("reminder"."id") IN (($1), ($2)))"#))
            #expect(rendering.values == [.int(1), .int(2)])
        }

        @Test func `in an empty list is false, as SQL has no empty list`() throws {
            let rendering = try Numbered().render(Reminder.where { $0.id.in([Int]()) }.select(\.title).query)
            #expect(rendering.sql.hasSuffix("WHERE ((1 = 0))"))
            #expect(rendering.values == [])
        }

        @Test func `not in an empty list is true`() throws {
            let rendering = try Numbered().render(Reminder.where { $0.id.not(in: [Int]()) }.select(\.title).query)
            #expect(rendering.sql.hasSuffix("WHERE ((1 = 1))"))
        }

        @Test func `not in binds each element`() throws {
            let rendering = try Numbered().render(Reminder.where { $0.title.not(in: ["a"]) }.select(\.id).query)
            #expect(rendering.sql.hasSuffix(#"WHERE (("reminder"."title") NOT IN (($1)))"#))
        }
    }
}

extension `SQL Tests` {
    @Suite struct `Dialect keywords in statements` {
        @Test func `is renders through the dialect`() throws {
            let fragment = Reminder.where { $0.title.is(Optional("Taxes")) }.query
            #expect(try Numbered().render(fragment).sql.contains(#""reminder"."title") IS NOT DISTINCT FROM ($1)"#))
        }

    }
}

struct Positional: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "?" }
    var defaultPrimaryKey: String { "NULL" }
}

extension `SQL Tests` {
    @Suite struct `An absent primary key` {
        let insert = Reminder.insert {
            Reminder.Draft(id: 1, title: "Groceries")
            Reminder.Draft(title: "Taxes")
        }

        @Test func `renders as the standard DEFAULT`() throws {
            let rendering = try Numbered().render(insert.query)
            #expect(rendering.sql.hasSuffix("VALUES\n($1, $2, $3), (DEFAULT, $4, $5)"))
            #expect(rendering.values == [.int(1), .text("Groceries"), .bool(false), .text("Taxes"), .bool(false)])
        }

        @Test func `renders as the dialect spells it`() throws {
            #expect(try Positional().render(insert.query).sql.hasSuffix("VALUES\n(?, ?, ?), (NULL, ?, ?)"))
        }
    }
}

extension `SQL Tests` {
    @Suite struct `Statement modifiers` {
        @Test func `an insert places its modifier after the verb`() throws {
            let insert = Reminder.insert { Reminder.Draft(title: "Groceries") }._modifying("OR REPLACE")
            #expect(try Numbered().render(insert.query).sql.hasPrefix(#"INSERT OR REPLACE INTO "reminder""#))
        }

        @Test func `an update places its modifier after the verb`() throws {
            let update = Reminder.update { $0.title = #bind("Taxes") }._modifying("OR IGNORE")
            #expect(try Numbered().render(update.query).sql.hasPrefix(#"UPDATE OR IGNORE "reminder""#))
        }
    }
}

extension `SQL Tests` {
    @Suite struct `JSON encoding` {
        @Test func `a boolean enters JSON through the dialect`() throws {
            let fragment = Bool._queryFragment(jsonEncoding: "\(quote: "isCompleted")")
            #expect(fragment.debugDescription == #""isCompleted""#)
            #expect(try Positional().render(fragment).sql == #""isCompleted""#)
        }

        @Test func `other values enter JSON unchanged`() {
            #expect(String._queryFragment(jsonEncoding: "\(quote: "title")").debugDescription == #""title""#)
        }
    }
}

extension `SQL Tests` {
    @Suite struct `Ordering terms` {
        @Table("remark")
        struct Remark {
            let id: Int
            var note: String?
        }

        @Test func `a direction and null ordering render after the expression`() throws {
            let sql = try Numbered().render(Reminder.order { $0.title.ordered(.descending, nulls: .last) }.query).sql
            #expect(sql.contains(#"ORDER BY "reminder"."title" DESC NULLS LAST"#))
        }

        @Test func `asc without null ordering renders only the direction`() throws {
            let sql = try Numbered().render(Reminder.order { $0.title.asc() }.query).sql
            #expect(sql.contains(#"ORDER BY "reminder"."title" ASC"#))
            #expect(!sql.contains("NULLS"))
        }

        @Test func `an optional column renders its nulls last ascending and first descending`() throws {
            #expect(try order(of: Remark.order { $0.note.asc() }) == #""remark"."note" ASC NULLS LAST"#)
            #expect(try order(of: Remark.order { $0.note.desc() }) == #""remark"."note" DESC NULLS FIRST"#)
            #expect(try order(of: Remark.order { $0.note.ordered(.descending) }) == #""remark"."note" DESC NULLS FIRST"#)
        }

        @Test func `a stated null position wins, such as the engine's own that an SQLite index needs behind a first term`() throws {
            #expect(try order(of: Remark.order { $0.note.asc(nulls: .first) }) == #""remark"."note" ASC NULLS FIRST"#)
            #expect(try order(of: Remark.order { $0.note.desc(nulls: .last) }) == #""remark"."note" DESC NULLS LAST"#)
        }

        @Test func `a bare optional column renders its nulls last and a required one nothing`() throws {
            #expect(try order(of: Remark.order { ($0.note, $0.id) }) == #""remark"."note" NULLS LAST, "remark"."id""#)
            #expect(try order(of: Remark.order(by: \.note)) == #""remark"."note" NULLS LAST"#)
            #expect(try order(of: Remark.order(by: \.id)) == #""remark"."id""#)
            #expect(try order(of: Remark.where { $0.id > 1 }.order(by: \.note)) == #""remark"."note" NULLS LAST"#)
        }

        @Test func `a window orders an optional column with its nulls last and partitions by it bare`() throws {
            let window = SQL.Window.rowNumber().over { $0.partition(by: Remark.columns.note).order(by: Remark.columns.note) }
            #expect(try Numbered().render(window.fragment).sql.hasSuffix(#"(PARTITION BY "remark"."note" ORDER BY "remark"."note" NULLS LAST)"#))
            let built = SQL.Window.rowNumber().over { $0.order { (Remark.columns.note, Remark.columns.id) } }
            #expect(try Numbered().render(built.fragment).sql.hasSuffix(#"(ORDER BY "remark"."note" NULLS LAST, "remark"."id")"#))
        }

        @Test func `a text aggregate orders an optional column with its nulls last`() throws {
            let text = Remark.columns.note.concatenated(separator: ",", order: Remark.columns.note)
            #expect(try Numbered().render(text.fragment).sql.hasSuffix(#" ORDER BY "remark"."note" NULLS LAST)"#))
        }

        @Test func `the newest rows keep the null position they state`() throws {
            let sql = try Numbered().render(Remark.newest(per: { $0.id }, by: { $0.note }).query).sql
            #expect(sql.contains(#"ORDER BY "remark"."note" DESC NULLS LAST)"#))
        }

        private func order(of statement: some SQL.Statement) throws -> String {
            let sql = try Numbered().render(statement.query).sql
            let start = try #require(sql.firstRange(of: "ORDER BY "))
            return String(sql[start.upperBound...])
        }
    }
}

struct Unbounded: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "?" }
    var unboundedLimit: String { "-1" }
    var roundOpen: String { "CAST(" }
    var roundClose: String { " AS DOUBLE PRECISION)" }
    var roundOperandOpen: String { "CAST(" }
    var roundOperandClose: String { " AS NUMERIC)" }
    var roundPrecisionOpen: String { "CAST(" }
    var roundPrecisionClose: String { " AS INTEGER)" }
}

extension `SQL Tests` {
    @Suite struct `An offset without a limit` {
        let select = Reminder.offset(10).select(\.title)

        @Test func `renders the standard unbounded limit`() throws {
            #expect(try Numbered().render(select.query).sql.hasSuffix("LIMIT ALL OFFSET $1"))
        }

        @Test func `renders the unbounded limit as the dialect spells it`() throws {
            #expect(try Unbounded().render(select.query).sql.hasSuffix("LIMIT -1 OFFSET ?"))
        }
    }
}

extension `SQL Tests` {
    @Suite struct `Rounding` {
        @Test func `renders the standard round`() throws {
            #expect(try Numbered().render(2.5.round().fragment) == ISO.`9075`.`2`.Rendering(sql: "round($1)", values: [.double(2.5)]))
            #expect(try Numbered().render(2.5.round(1).fragment) == ISO.`9075`.`2`.Rendering(sql: "round($1, $2)", values: [.double(2.5), .int(1)]))
        }

        @Test func `asks the dialect to convert the operand, the precision and the result`() throws {
            #expect(try Unbounded().render(2.5.round().fragment).sql == "CAST(round(CAST(? AS NUMERIC)) AS DOUBLE PRECISION)")
            #expect(try Unbounded().render(2.5.round(1).fragment).sql == "CAST(round(CAST(? AS NUMERIC), CAST(? AS INTEGER)) AS DOUBLE PRECISION)")
        }
    }
}
