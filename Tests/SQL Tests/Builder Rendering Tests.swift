import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Table
struct Subtask {
    let id: Int
    var reminderID: Int
    var name = ""
}

struct Insensitive: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "$\(position)" }
    var caseInsensitiveLike: String { "ILIKE" }
    var caseFoldOpen: String { "" }
    var caseFoldClose: String { "" }
}

private func sql(_ fragment: ISO.`9075`.`2`.Fragment) throws(ISO.`9075`.`2`.Value.Failure) -> String {
    try Numbered().render(fragment).sql
}

extension `SQL Tests` {
    @Suite struct `Rendering builders` {
        @Test func `group by and having render after the filter`() throws {
            let select = Reminder.group(by: \.isCompleted).having { $0.id.count() > 1 }.select { ($0.isCompleted, $0.id.count()) }
            let rendered = try sql(select.query)
            #expect(
                rendered == """
                    SELECT "reminder"."isCompleted", count("reminder"."id")
                    FROM "reminder"
                    GROUP BY "reminder"."isCompleted"
                    HAVING ((count("reminder"."id")) > ($1))
                    """
            )
        }

        @Test func `an ordered-set aggregate orders within its group before its filter`() throws {
            let aggregate = SQL.Query.Aggregate<Int?>(
                "percentile_disc",
                [ISO.`9075`.`2`.Fragment("0.5")],
                within: Reminder.columns.id.fragment,
                filter: Reminder.columns.isCompleted.fragment
            )
            #expect(
                try sql(aggregate.fragment)
                    == #"percentile_disc(0.5) WITHIN GROUP (ORDER BY "reminder"."id") FILTER (WHERE "reminder"."isCompleted")"#
            )
            #expect(try sql(aggregate.over().fragment).hasSuffix(" OVER ()"))
        }

        @Test func `intersect and except join two selects`() throws {
            let open = Reminder.where { !$0.isCompleted }.select(\.id)
            let titled = Reminder.where { $0.title.eq("Taxes") }.select(\.id)
            for (compound, keyword) in [(try sql(open.intersect(titled).query), "INTERSECT"), (try sql(open.except(titled).query), "EXCEPT")] {
                #expect(
                    compound == """
                        SELECT "reminder"."id"
                        FROM "reminder"
                        WHERE (NOT ("reminder"."isCompleted"))
                          \(keyword)
                        SELECT "reminder"."id"
                        FROM "reminder"
                        WHERE (("reminder"."title") = ($1))
                        """
                )
            }
        }

        @Test func `find filters on the primary key`() throws {
            let one = try sql(Reminder.find(1).query)
            let two = try sql(Reminder.find([1, 2]).query)
            #expect(one.hasSuffix(#"WHERE (("reminder"."id") IN (($1)))"#))
            #expect(two.hasSuffix(#"WHERE (("reminder"."id") IN (($1), ($2)))"#))
        }

        @Test func `distinct renders after SELECT`() throws {
            let rendered = try sql(Reminder.distinct().select(\.title).query)
            #expect(rendered == "SELECT DISTINCT \"reminder\".\"title\"\nFROM \"reminder\"")
        }

        @Test func `unscoped selects every row of the table`() throws {
            let rendered = try sql(Reminder.unscoped.select(\.id).query)
            #expect(rendered == "SELECT \"reminder\".\"id\"\nFROM \"reminder\"")
        }

        @Test func `a left join renders LEFT JOIN with its constraint`() throws {
            let select = Reminder.select(\.title).join(left: Subtask.select(\.name)) { $0.id.eq($1.reminderID) }
            let rendered = try sql(select.query)
            #expect(
                rendered == """
                    SELECT "reminder"."title", "subtask"."name"
                    FROM "reminder"
                    LEFT JOIN "subtask" ON ("reminder"."id") = ("subtask"."reminderID")
                    """
            )
        }

        @Test func `a searched case renders each when and its else`() throws {
            let rendering = try Numbered().render(Reminder.select { SQL.Case().when($0.isCompleted, then: "done").else("open") }.query)
            #expect(rendering.sql.hasPrefix(#"SELECT CASE WHEN "reminder"."isCompleted" THEN $1 ELSE $2 END"#))
            #expect(rendering.values == [.text("done"), .text("open")])
        }

        @Test func `a simple case compares its base with each when`() throws {
            let rendering = try Numbered().render(Reminder.select { SQL.Case($0.id).when(1, then: "first").else("later") }.query)
            #expect(rendering.sql.hasPrefix(#"SELECT CASE "reminder"."id" WHEN $1 THEN $2 ELSE $3 END"#))
            #expect(rendering.values == [.int(1), .text("first"), .text("later")])
        }
    }
}

extension `SQL Tests` {
    @Suite struct `Matching text` {
        @Test func `like matches with case through the standard LIKE`() throws {
            let rendered = try sql(Reminder.where { $0.title.like("Ta%") }.query)
            #expect(rendered.hasSuffix(#"WHERE (("reminder"."title" LIKE $1))"#))
        }

        @Test func `like ignoring case lowers both sides in the standard`() throws {
            let rendered = try sql(Reminder.where { $0.title.like(ignoringCase: "ta%") }.query)
            #expect(rendered.hasSuffix(#"WHERE ((LOWER("reminder"."title") LIKE LOWER($1)))"#))
        }

        @Test func `like ignoring case renders as the dialect spells it`() throws {
            let rendered = try Insensitive().render(Reminder.where { $0.title.like(ignoringCase: "ta%") }.query).sql
            #expect(rendered.hasSuffix(#"WHERE (("reminder"."title" ILIKE $1))"#))
        }

        @Test func `hasPrefix escapes the prefix and binds it with a trailing wildcard`() throws {
            let rendering = try Numbered().render(Reminder.where { $0.title.hasPrefix("50%_") }.query)
            #expect(rendering.values == [.text(#"50\%\_%"#), .text("\\")])
            #expect(rendering.sql.hasSuffix(#"WHERE (("reminder"."title" LIKE $1 ESCAPE $2))"#))
        }
    }
}

extension `SQL Tests` {
    @Suite struct `A select and a filter` {
        @Test func `and with no rows makes the select empty`() throws {
            let rendered = try sql(Reminder.select(\.id).and(Reminder.none).query)
            #expect(rendered.isEmpty)
        }

        @Test func `and with a filter adds its predicates`() throws {
            let rendered = try sql(Reminder.select(\.id).and(Reminder.where { $0.isCompleted }).query)
            #expect(rendered.hasSuffix(#"WHERE ("reminder"."isCompleted")"#))
        }
    }
}

extension `SQL Tests` {
    @Suite struct `Binding in a fragment` {
        @Test func `bind of an absent optional binds NULL`() throws {
            let title: String? = nil
            let rendering = try Numbered().render("SELECT \(bind: title)")
            #expect(rendering == ISO.`9075`.`2`.Rendering(sql: "SELECT $1", values: [.null]))
        }

        @Test func `bind of a present optional binds its value`() throws {
            let title: String? = "Taxes"
            let rendering = try Numbered().render("SELECT \(bind: title)")
            #expect(rendering == ISO.`9075`.`2`.Rendering(sql: "SELECT $1", values: [.text("Taxes")]))
        }
    }
}
