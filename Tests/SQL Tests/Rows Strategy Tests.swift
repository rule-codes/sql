import SQL
import SQL_Macros
import SQL_Test
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Test_Runner_Apple_Testing_Bridge
import Test_Runner_Inline_Snapshot
import Testing
import Time

private struct Failure: Swift.Error, CustomStringConvertible {
    var description: String { "no such table" }
}

enum `Rows Strategy Tests` {}

extension `Rows Strategy Tests` {
    @Table
    struct Row {
        var id: Int
        var title: String
        var note: String?
    }

    @Suite(.snapshots(record: .never), .hang)
    struct `The rows strategy` {
        @Test func `draws a tuple row with one column per element`() async {
            await snapshot(as: .rows { _ in [(1, "One", Int?.none), (22, "Two", Int?.some(3))] }) {
                Row.all
            } matches: {
                """
                ┌────┬───────┬─────┐
                │ 1  │ "One" │ nil │
                │ 22 │ "Two" │ 3   │
                └────┴───────┴─────┘
                """
            }
        }

        @Test func `draws a struct row with one line per stored property`() async {
            await snapshot(as: .rows { _ in [Row(id: 1, title: "One", note: nil)] }) {
                Row.all
            } matches: {
                """
                ┌─────────────────┐
                │ Row(            │
                │   id: 1,        │
                │   title: "One", │
                │   note: nil     │
                │ )               │
                └─────────────────┘
                """
            }
        }

        @Test func `draws an optional property that has a value as the value`() async {
            await snapshot(as: .rows { _ in [Row(id: 1, title: "One", note: "x")] }) {
                Row.all
            } matches: {
                """
                ┌─────────────────┐
                │ Row(            │
                │   id: 1,        │
                │   title: "One", │
                │   note: "x"     │
                │ )               │
                └─────────────────┘
                """
            }
        }

        @Test func `writes an expression as its SQL`() async {
            await snapshot(as: .sql) {
                Row.columns.id + 1
            } matches: {
                """
                ("row"."id") + (1)
                """
            }
        }

        @Test func `draws a bindable value without a description as the literal it binds as`() async {
            await snapshot(as: .rows { _ in [(1, Time.Instant(secondsSinceUnixEpoch: 42))] }) {
                Row.all
            } matches: {
                """
                ┌───┬─────────────────────────────────────┐
                │ 1 │ TIMESTAMP '1970-01-01 00:00:42.000' │
                └───┴─────────────────────────────────────┘
                """
            }
        }

        @Test func `draws what the drawing returns, in a cell and in a property`() async {
            await snapshot(
                as: .rows(
                    { _ in [(Row(id: 1, title: "One", note: "secret"), "secret")] },
                    drawing: { ($0 as? String) == "secret" ? "<redacted>" : nil }
                )
            ) {
                Row.all
            } matches: {
                """
                ┌────────────────────┬────────────┐
                │ Row(               │ <redacted> │
                │   id: 1,           │            │
                │   title: "One",    │            │
                │   note: <redacted> │            │
                │ )                  │            │
                └────────────────────┴────────────┘
                """
            }
        }

        @Test func `draws no rows as no results`() async {
            await snapshot(as: .rows { _ in [Int]() }) {
                Row.all
            } matches: {
                """
                (No results)
                """
            }
        }

        @Test func `draws a thrown error as its description`() async {
            await snapshot(as: .rows { _ -> [Int] in throw Failure() }) {
                Row.all
            } matches: {
                """
                no such table
                """
            }
        }
    }
}
