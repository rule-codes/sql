import Cardinal
import ISO_9075_3
import SQL
import SQL_Test_Support
import Synchronization
import Testing

private final class Log: Sendable {
    // SAFETY: an observer is synchronous, so no actor can own what it writes.
    private let state = Mutex<[SQL.Observation]>([])

    var seen: [SQL.Observation] { state.withLock { $0 } }

    func add(_ observation: SQL.Observation) { state.withLock { $0.append(observation) } }
}

private struct Broken: Swift.Error, CustomStringConvertible {
    var description: String { "broken" }
}

@Suite struct `SQL.Observation Tests` {
    @Test func `an observer sees each statement with its rows, until it is cancelled`() {
        let observers = SQL.Observation.Observers()
        let log = Log()
        #expect(observers.isEmpty)
        let subscription = observers.observe { log.add($0) }
        #expect(!observers.isEmpty)
        let value = observers.measure("SELECT 1", { [1, 2] }, rows: { Cardinal(UInt($0.count)) })
        #expect(value == [1, 2])
        #expect(log.seen.map(\.statement) == ["SELECT 1"])
        #expect(log.seen.map(\.rows) == [2])
        #expect(log.seen.map(\.failure) == [nil])
        subscription.cancel()
        subscription.cancel()
        #expect(observers.isEmpty)
        #expect(observers.measure("SELECT 2", { 3 }, rows: { _ in 1 }) == 3)
        #expect(log.seen.count == 1)
    }

    @Test func `a statement that fails is seen with its failure, and the error is thrown on`() {
        let observers = SQL.Observation.Observers()
        let log = Log()
        let subscription = observers.observe { log.add($0) }
        #expect(throws: Broken.self) {
            try observers.measure("SELECT", { () throws(Broken) -> Int in throw Broken() }, rows: { _ in 1 })
        }
        #expect(log.seen.map(\.failure) == ["broken"])
        #expect(log.seen.map(\.rows) == [0])
        subscription.cancel()
    }

    @Test func `a subscription that is let go stops its observer`() {
        let observers = SQL.Observation.Observers()
        do {
            let subscription = observers.observe { _ in }
            #expect(!observers.isEmpty)
            _ = consume subscription
        }
        #expect(observers.isEmpty)
    }

    @Test func `a wait is told to the observers of waits and not to those of statements`() async {
        let observers = SQL.Observation.Observers()
        let log = Log()
        // SAFETY: an observer is synchronous, so no actor can own what it writes.
        let waits = Mutex<[SQL.Observation.Wait]>([])
        let statements = observers.observe { log.add($0) }
        let subscription = observers.waits.observe { wait in waits.withLock { $0.append(wait) } }
        #expect(await observers.waits.measure { 7 } == 7)
        subscription.cancel()
        #expect(await observers.waits.measure { 8 } == 8)
        #expect(waits.withLock { $0.count } == 1)
        #expect(log.seen.isEmpty)
        statements.cancel()
    }

    @Test func `a statement over its bound, or failed, is logged with the name of its database`() {
        let bound = SQL.Observation.Bound(rows: 1, duration: .seconds(1))
        let within = SQL.Observation(statement: "select 1", rows: 1, duration: .seconds(1))
        let over = SQL.Observation(statement: "select 2", rows: 2, duration: .zero)
        #expect(!bound.exceeded(by: within))
        #expect(bound.exceeded(by: over))
        #expect(bound.line(over, database: "a database").hasPrefix("a database: a statement over its bound of 1 rows"))
        let failed = SQL.Observation(statement: "select 3", rows: 0, duration: .zero, failure: "gone")
        #expect(bound.line(failed, database: "a database").hasPrefix("a database: a statement failed with 0 rows"))
    }
}

private struct Watched: SQL.Observation.Database {
    let recording = SQL.Recording()
    let observers = SQL.Observation.Observers()

    func observe(statements observer: @escaping @Sendable (SQL.Observation) -> Void) -> SQL.Observation.Subscription {
        observers.observe(observer)
    }

    nonisolated(nonsending) func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing SQL.Recording.Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value { try await recording.read(body) }

    nonisolated(nonsending) func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing SQL.Recording.Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value { try await recording.write(body) }

    nonisolated(nonsending) func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing SQL.Recording.Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value { try await recording.withRollback(body) }
}

extension `SQL.Observation Tests` {
    @Test func `a log holds the statements that failed or passed the bound, and no other`() {
        let database = Watched()
        // SAFETY: a log is written synchronously, so no actor can own what it holds.
        let lines = Mutex<[String]>([])
        let subscription = database.log(over: SQL.Observation.Bound(rows: 1, duration: .seconds(1)), database: "main") { line in
            lines.withLock { $0.append(line) }
        }
        database.observers.emit(SQL.Observation(statement: "select 1", rows: 1, duration: .zero))
        database.observers.emit(SQL.Observation(statement: "select 2", rows: 2, duration: .zero))
        database.observers.emit(SQL.Observation(statement: "select 3", rows: 0, duration: .zero, failure: "gone"))
        subscription.cancel()
        #expect(lines.withLock { $0.map { String($0.prefix(26)) } } == ["main: a statement over its", "main: a statement failed w"])
    }
}
