import ISO_9075_3
import SQL
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

enum `SQL.Transaction Tests` {}

extension `SQL.Transaction Tests` {
    enum Refusal: SQL.Failure, Equatable {
        case database(ISO.`9075`.`3`.Error)
        case rule

        init(_ error: ISO.`9075`.`3`.Error) { self = .database(error) }
    }

    struct Refusing: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Refusal) -> Int { throw .rule }
    }

    struct Answering: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Refusal) -> Int { 7 }
    }

    @Suite(.hang) struct Test {
        @Test func `A transaction gives its value, its own failure, or the database's error as that failure`() async throws {
            let database = SQL.Recording()
            #expect(try await database.read(Answering()) == 7)
            #expect(try await database.write(Answering()) == 7)
            await #expect(throws: Refusal.rule) { try await database.read(Refusing()) }
            await #expect(throws: Refusal.rule) { try await database.write(Refusing()) }
            database.fail(.decoding("refused"))
            await #expect(throws: Refusal.database(.decoding("refused"))) { try await database.read(Answering()) }
            database.fail(.decoding("refused"))
            await #expect(throws: Refusal.database(.decoding("refused"))) { try await database.write(Answering()) }
            #expect(database.scopes == [.read, .write, .read, .write, .read, .write])
        }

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

        @Test func `A read as a failure returns the body's value, and throws the body's database error as that failure`() async throws {
            let database = SQL.Recording()
            let value = try await database.read(as: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in 7 }
            #expect(value == 7)
            await #expect(throws: Refusal.database(.decoding("unread"))) {
                try await database.read(as: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in throw .decoding("unread") }
            }
            #expect(database.scopes == [.read, .read])
        }

        @Test func `A write as a failure throws the body's database error as that failure`() async {
            let database = SQL.Recording()
            await #expect(throws: Refusal.database(.decoding("unwritten"))) {
                try await database.write(as: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in throw .decoding("unwritten") }
            }
            #expect(database.scopes == [.write])
        }

        @Test func `A read or a write as a failure whose database fails throws that failure made from the database's error`() async {
            let database = SQL.Recording()
            database.fail(.decoding("refused"))
            await #expect(throws: Refusal.database(.decoding("refused"))) {
                try await database.read(as: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in 7 }
            }
            database.fail(.decoding("refused"))
            await #expect(throws: Refusal.database(.decoding("refused"))) {
                try await database.write(as: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in 7 }
            }
        }

        @Test func `A lifted read whose database fails throws the caller's failure made from the database's error`() async {
            let database = SQL.Recording()
            database.fail(.decoding("refused"))
            await #expect(throws: Refusal.database(.decoding("refused"))) {
                try await database.read(lifting: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(Refusal) in 7 }
            }
            #expect(database.scopes == [.read])
        }

        @Test func `A lifted write whose database fails throws the caller's failure made from the database's error`() async {
            let database = SQL.Recording()
            database.fail(.decoding("refused"))
            await #expect(throws: Refusal.database(.decoding("refused"))) {
                try await database.write(lifting: Refusal.self) { (_: borrowing SQL.Recording.Connection) throws(Refusal) in 7 }
            }
            #expect(database.scopes == [.write])
        }
    }
}
