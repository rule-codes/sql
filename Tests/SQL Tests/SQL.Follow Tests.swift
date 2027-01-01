import ISO_9075_3
import SQL
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Synchronization
import Testing

private struct Followed: SQL.Follow.Database {
    typealias Connection = SQL.Recording.Connection

    let recording = SQL.Recording()
    let answers: Int
    var failure: ISO.`9075`.`3`.Error?

    @_disfavoredOverload
    nonisolated(nonsending) func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try await recording.read(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try await recording.write(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try await recording.withRollback(body)
    }

    func follow<Value: Equatable & Sendable>(
        on isolation: isolated any Actor,
        _ body: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Value
    ) async throws(ISO.`9075`.`3`.Error) -> SQL.Follow.Read<Value> {
        if answers == 0, let failure { throw failure }
        var values: [Value] = []
        for _ in 0..<answers {
            let value = try await recording.read { (connection: borrowing Connection) throws(ISO.`9075`.`3`.Error) in try body(connection) }
            if values.last != value { values.append(value) }
        }
        var left = values[...]
        return SQL.Follow.Read { (_: isolated (any Actor)?) async throws(ISO.`9075`.`3`.Error) -> Value? in
            if let value = left.popFirst() { return value }
            if let failure { throw failure }
            return nil
        }
    }
}

private final class Count: Sendable {
    private let state = Atomic<Int>(0)
    func next() -> Int { state.add(1, ordering: .relaxed).newValue }
}

private struct Refused: Swift.Error, Equatable {}

@Suite(.hang) struct `SQL.Follow Tests` {
    @Test @MainActor func `a followed read gives each new answer, then ends`() async throws {
        let count = Count()
        var answers: [Int] = []
        for try await answer in try await Followed(answers: 2).observe({ (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in count.next() }) {
            answers.append(answer)
        }
        #expect(answers == [1, 2])
        var iterator = try await Followed(answers: 3).observe { (_: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in 8 }.makeAsyncIterator()
        #expect(try await iterator.next() == 8)
        #expect(try await iterator.next() == nil)
    }

    @Test func `a stream of answers ends when the read ends`() async throws {
        let count = Count()
        var answers: [Int] = []
        for try await answer in Followed(answers: 3).following({ (_: borrowing SQL.Recording.Connection) in count.next() }) { answers.append(answer) }
        #expect(answers == [1, 2, 3])
    }

    @Test func `a stream throws the body's own error`() async {
        await #expect(throws: Refused.self) {
            for try await _ in Followed(answers: 3).following({ (_: borrowing SQL.Recording.Connection) throws(Refused) -> Int in throw Refused() }) {}
        }
    }

    @Test(arguments: [0, 1]) func `a stream throws the database's error`(answers: Int) async {
        await #expect(throws: ISO.`9075`.`3`.Error.self) {
            for try await _ in Followed(answers: answers, failure: .decoding("lost")).following({ (_: borrowing SQL.Recording.Connection) in 1 }) {}
        }
    }
}
