import SQL
import SQL_Macros
import Testing

@Suite struct `SQL.Sectioning.Builder Tests` {
    @Table("tasks")
    struct Task {
        let id: Int
        var title = ""
        var list: String?
    }

    @Test(arguments: [true, false]) func `the branch taken gives the section, with its order`(isGrouped: Bool) {
        let columns = Task.columns
        func section(@SQL.Sectioning<String?>.Builder _ build: () -> SQL.Sectioning<String?>) -> SQL.Sectioning<String?> { build() }
        let statement = Task.select(\.id).sectioned(
            by: section {
                if isGrouped {
                    columns.list
                } else {
                    columns.list.desc()
                }
            }
        )
        #expect(
            statement.query.debugDescription
                == """
                SELECT "tasks"."id", "tasks"."list"
                FROM "tasks"
                ORDER BY "tasks"."list"\(isGrouped ? " NULLS LAST" : " DESC NULLS FIRST")
                """
        )
    }
}
