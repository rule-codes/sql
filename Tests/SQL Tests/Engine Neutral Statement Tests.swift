import ISO_9075_2
import Order
import SQL_Macros
import Testing

@testable import SQL

extension `SQL Tests` {
    @Suite struct `Statements that both engines accept` {
        @Table("counter")
        struct Counter {
            let n: Int
        }

        @Table
        struct Note {
            let id: Int
            var rank: Int?
        }

        @Test func `a common table expression that reads itself is recursive`() throws {
            let rendering = try Numbered().render(
                SQL.With {
                    Counter.where { $0.n < 3 }.select { Counter.Columns(n: $0.n + 1) }
                } query: {
                    Counter.all
                }
                .query
            )
            #expect(rendering.sql.hasPrefix(#"WITH RECURSIVE "counter" AS ("#))
        }

        @Test func `a common table expression over another table is not recursive`() throws {
            let rendering = try Numbered().render(
                SQL.With {
                    Reminder.select { Counter.Columns(n: $0.id) }
                } query: {
                    Counter.all
                }
                .query
            )
            #expect(rendering.sql.hasPrefix(#"WITH "counter" AS ("#))
        }

        @Test func `an optional mapped in a case tests for null in its condition`() throws {
            let rendering = try Numbered().render(Note.select { $0.rank.map { $0 + 1 } }.query)
            #expect(rendering.sql.contains("CASE WHEN"))
            #expect(!rendering.sql.contains("WHEN 1"))
        }

        @Test func `a compound select orders by result position and is limited after its operands`() throws {
            let compound = Reminder.select(\.id).union(.all, Reminder.select(\.id))
            let rendering = try Numbered().render(compound.order(.descending).limit(2).query)
            #expect(rendering.sql.hasSuffix("ORDER BY 1 DESC\nLIMIT 2"))
            #expect(try Numbered().render(compound.order().query(maximum: 5)).sql.hasSuffix("ORDER BY 1 ASC\nLIMIT 6"))
        }

        @Test func `the negation of an empty filter is a boolean`() throws {
            let rendering = try Numbered().render(SQL.Where<Reminder>().not().select(\.id).query)
            #expect(rendering.sql.contains("NOT (TRUE)"))
        }

        @Test func `an intersection or difference with no rows on one side has no rows`() {
            #expect(Reminder.none.intersect(Reminder.all).query.isEmpty)
            #expect(Reminder.all.intersect(Reminder.none).query.isEmpty)
            #expect(Reminder.none.except(Reminder.all).query.isEmpty)
            #expect(!Reminder.all.except(Reminder.none).query.isEmpty)
            #expect(!Reminder.none.union(Reminder.all).query.isEmpty)
        }

        @Test func `a test over a statement with no rows never renders an empty subquery`() throws {
            let exists = try Numbered().render(Reminder.where { _ in Reminder.none.exists() }.select(\.id).query)
            #expect(exists.sql.contains("(1 = 0)"))
            #expect(!exists.sql.contains("EXISTS"))

            let membership = try Numbered().render(
                Reminder.where { $0.id.in(Reminder.none.select(\.id)) }.select(\.id).query
            )
            #expect(membership.sql.contains("(1 = 0)"))
        }

        @Test func `a filter with no rows keeps having no rows when another filter is added`() {
            #expect((Reminder.none + Reminder.where(\.isCompleted)).select(\.id).query.isEmpty)
        }
    }
}
