import SQL
import SQL_Macros
import Testing

@Suite struct `SQL.Sectioning Tests` {
    @Table("chores")
    struct Chore {
        let id: Int
        var title = ""
        var list: String?
    }

    @Test func `a table is selected with the name of each section and ordered by it first`() {
        let statement = Chore.where { $0.id > 1 }.sectioned(by: SQL.Sectioning(Chore.columns.list))
        #expect(
            statement.query.debugDescription
                == """
                SELECT "chores"."id", "chores"."title", "chores"."list", "chores"."list"
                FROM "chores"
                WHERE (("chores"."id") > (1))
                ORDER BY "chores"."list" NULLS LAST
                """
        )
    }

    @Test func `a section goes before the order of a selected column`() {
        let statement = Chore.order(by: \.id).select { $0.title }.sectioned(by: SQL.Sectioning(Chore.columns.list.desc()))
        #expect(
            statement.query.debugDescription
                == """
                SELECT "chores"."title", "chores"."list"
                FROM "chores"
                ORDER BY "chores"."list" DESC NULLS FIRST, "chores"."id"
                """
        )
    }

    @Test func `a joined statement can be sectioned`() {
        let statement = Chore.join(Chore.as(Other.self).all) { $0.id.eq($1.id) }
            .select { chore, _ in chore.title }
            .sectioned(by: SQL.Sectioning(Chore.columns.list))
        #expect(
            statement.query.debugDescription
                == """
                SELECT "chores"."title", "chores"."list"
                FROM "chores"
                JOIN "chores" AS "other" ON ("chores"."id") = ("other"."id")
                ORDER BY "chores"."list" NULLS LAST
                """
        )
    }

    enum Other: SQL.Alias {}
}
