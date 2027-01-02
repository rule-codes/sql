import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

private struct Followed: SQL.Follow.Database {
    enum Kind: CaseIterable { case right, repeating, ended, lost }

    typealias Connection = Answering<Int64>.Connection

    let kind: Kind
    let changes = AsyncStream<Void>.makeStream()
    let database = Answering(Int64(0)) { count, statement throws(ISO.`9075`.`3`.Error) in
        if statement.sql.hasPrefix("INSERT") { count += 1 }
        return statement.sql.hasPrefix("SELECT") ? [SQL.Row(["count": .int(count)])] : []
    }

    @_disfavoredOverload
    nonisolated(nonsending) func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try await database.read(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        defer { changes.continuation.yield() }
        return try await database.write(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try await database.withRollback(body)
    }

    func follow<Value: Equatable & Sendable>(
        on isolation: isolated any Actor,
        _ body: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Value
    ) async throws(ISO.`9075`.`3`.Error) -> SQL.Follow.Read<Value> {
        var last: Value?
        var left: [Value] = []
        var changes = changes.stream.makeAsyncIterator()
        return SQL.Follow.Read { [kind, database] (isolation: isolated (any Actor)?) async throws(ISO.`9075`.`3`.Error) -> Value? in
            if kind == .lost { throw .decoding("lost") }
            if let value = left.popLast() { return value }
            if kind == .ended, last != nil { return nil }
            repeat {
                let value = try await database.read { (connection: borrowing Connection) throws(ISO.`9075`.`3`.Error) in try body(connection) }
                if value != last {
                    last = value
                    if kind == .repeating { left = [value] }
                    return value
                }
            } while await changes.next(isolation: isolation) != nil
            return nil
        }
    }
}

@Suite(.hang) struct `Laws.following Tests` {
    @Test func `a database that gives each new answer once obeys the laws of a followed read`() async throws {
        #expect(try await Laws.following(Followed(kind: .right)) == [])
    }

    @Test func `a followed read that repeats, ends or fails breaks the laws of a followed read`() async throws {
        for kind in [Followed.Kind.repeating, .ended, .lost] {
            #expect(try await !Laws.following(Followed(kind: kind)).isEmpty)
        }
        #expect(try await Laws.following(Followed(kind: .lost)).map(\.law) == ["a followed read runs to the end"])
    }
}
