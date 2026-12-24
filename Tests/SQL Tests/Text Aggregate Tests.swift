import ISO_9075_2
import SQL
import SQL_Macros
import Testing

extension `SQL Tests` {
    @Suite struct `Text and ordered string aggregate` {
        @Test func `an integer cast to text renders a standard cast`() throws {
            let rendering = try Numbered().render(Reminder.select { $0.id.text() }.query)
            #expect(rendering.sql.contains("CAST("))
            #expect(rendering.sql.contains(" AS TEXT)"))
        }

        @Test func `an ordered string aggregate renders string_agg with order by and a bound separator`() throws {
            let rendering = try Numbered().render(
                Reminder.select { $0.title.concatenated(separator: ", ", order: $0.id) }.query
            )
            #expect(rendering.sql.contains(#"string_agg("#))
            #expect(rendering.sql.contains(" ORDER BY "))
            #expect(rendering.values.count == 1)
        }
    }
}
