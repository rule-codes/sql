import ISO_9075_3
import SQL
import SQL_Test_Support
import Testing

@Suite struct `SQL.Awaited Tests` {
    static let absent = ISO.`9075`.`3`.Error.connection("the database is not there yet")

    @Test func `every transaction over a database that is there runs on it`() async throws {
        let recording = SQL.Recording()
        let awaited = SQL.Awaited { recording }
        #expect(try await awaited.read { _ in 1 } == 1)
        #expect(try await awaited.write { _ in 2 } == 2)
        #expect(try await awaited.withRollback { _ in 3 } == 3)
        #expect(try await awaited.alter { _ in 4 } == 4)
        #expect(recording.scopes == [.read, .write, .rollback, .write])
    }

    @Test func `every transaction over a database that is not there yet is a connection error`() async {
        let awaited = SQL.Awaited { nil as SQL.Recording? }
        await #expect(throws: Self.absent) { try await awaited.read { _ in 1 } }
        await #expect(throws: Self.absent) { try await awaited.write { _ in 2 } }
        await #expect(throws: Self.absent) { try await awaited.withRollback { _ in 3 } }
        await #expect(throws: ISO.`9075`.`3`.Failure<Never>.database(Self.absent)) { try await awaited.alter { _ in 4 } }
    }
}
