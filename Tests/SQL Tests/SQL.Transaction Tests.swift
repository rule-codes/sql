import ISO_9075_Call_Level_Interface
import SQL
import SQL_Test_Support
import Testing

enum `SQL.Transaction Tests` {}

extension `SQL.Transaction Tests` {
    enum Refusal: SQL.Failure, Equatable {
        case database(ISO.`9075`.Error)
        case rule

        init(_ error: ISO.`9075`.Error) { self = .database(error) }
    }

    @Suite struct Test {
        @Test func `A lifted read runs in a read scope and returns the body's value`() async throws {
            let database = SQL.Recording()
            let value = try await database.read(lifting: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(Refusal) in 7 }
            #expect(value == 7)
            #expect(database.scopes == [.read])
        }

        @Test func `A lifted write runs in a write scope and throws the body's own error`() async {
            let database = SQL.Recording()
            await #expect(throws: Refusal.rule) {
                try await database.write(lifting: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(Refusal) in throw .rule }
            }
            #expect(database.scopes == [.write])
        }

        @Test func `A database error inside a lifted write becomes the failure type`() async {
            let database = SQL.Recording()
            await #expect(throws: Refusal.database(.execution("boom"))) {
                try await database.write(lifting: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(Refusal) in
                    throw Refusal(ISO.`9075`.Error.execution("boom"))
                }
            }
        }
    }
}
