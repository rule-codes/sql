import ISO_9075_2
import SQL
import SQL_Macros
import Testing
import Time

@Table
struct Appointment {
    let id: Int
    var at: Time.Instant
}

extension `SQL Tests` {
    @Suite struct `Day of a timestamp` {
        @Test func `the day start renders the standard keywords`() throws {
            let rendering = try Numbered().render(Appointment.select { $0.at.day() }.query)
            #expect(rendering.sql.contains(#"CAST(CAST("appointment"."at" AS DATE) AS TIMESTAMP)"#))
        }

        @Test func `adding days renders the standard interval and binds the count`() throws {
            let rendering = try Numbered().render(Appointment.select { $0.at.adding(days: 3) }.query)
            #expect(rendering.sql.contains(#"("appointment"."at" + $1 * INTERVAL '1' DAY)"#))
            #expect(rendering.values == [.int(3)])
        }

        @Test func `subtracting days adds the negated count`() throws {
            let rendering = try Numbered().render(Appointment.select { $0.at.subtracting(days: 3) }.query)
            #expect(rendering.sql.contains(#"+ -($1) * INTERVAL"#))
        }
    }
}
