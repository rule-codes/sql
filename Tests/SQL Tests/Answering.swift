import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Synchronization

final class Answering<State: Sendable>: SQL.Observation.Database {
    typealias Answer = @Sendable (inout State, ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> [SQL.Row]

    // SAFETY: a body runs its statements in synchronous code, where no actor can own the state it reads and writes.
    private let committed: Mutex<State>
    private let answer: Answer
    private let observers = SQL.Observation.Observers()

    init(_ state: State, _ answer: @escaping Answer) {
        self.committed = Mutex(state)
        self.answer = answer
    }
}

extension Answering where State == Void {
    convenience init(_ answer: @escaping @Sendable (String) throws(ISO.`9075`.`3`.Error) -> [SQL.Row]) {
        self.init(()) { _, statement throws(ISO.`9075`.`3`.Error) in try answer(statement.sql) }
    }
}

extension Answering {
    func observe(statements observer: @escaping @Sendable (SQL.Observation) -> Void) -> SQL.Observation.Subscription {
        observers.observe(observer)
    }

    @_disfavoredOverload
    nonisolated(nonsending) func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try scope(keeping: true, body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try scope(keeping: true, body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try scope(keeping: false, body)
    }

    private func scope<Value, Thrown: Swift.Error>(
        keeping: Bool,
        _ body: (borrowing Connection) throws(Thrown) -> sending Value
    ) throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try committed.withLock { state throws(ISO.`9075`.`3`.Failure<Thrown>) in
            let working = Working(state)
            do throws(Thrown) {
                let value = try body(Connection(database: self, working: working))
                if keeping { state = working.state }
                return value
            } catch {
                throw .body(error)
            }
        }
    }

    fileprivate func rows(_ statement: ISO.`9075`.`2`.Rendering, in working: Working) throws(ISO.`9075`.`3`.Error) -> [SQL.Row] {
        try observers.measure(
            statement.sql,
            { () throws(ISO.`9075`.`3`.Error) in try answer(&working.state, statement) },
            rows: { Cardinal(UInt($0.count)) }
        )
    }
}

extension Answering {
    final class Working {
        var state: State

        init(_ state: State) { self.state = state }
    }
}

extension Answering {
    struct Connection: ISO.`9075`.`3`.Connection, ~Copyable, ~Escapable {
        let database: Answering
        let working: Working

        @_lifetime(borrow working)
        init(database: Answering, working: borrowing Working) {
            self.database = database
            self.working = copy working
        }

        var dialect: Numbered { Numbered() }

        func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal {
            Cardinal(UInt(try database.rows(statement, in: working).count))
        }

        func fetchAll<Value>(
            _ statement: ISO.`9075`.`2`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> [Value] {
            try database.rows(statement, in: working).map { row throws(ISO.`9075`.`3`.Error) in try decode(row) }
        }
    }
}
