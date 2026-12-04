public import ISO_9075_Call_Level_Interface
public import SQL
internal import Synchronization

extension SQL {
    public final class Recording: ISO.`9075`.Database {
        private let state = Mutex(State())

        public init() {}
    }
}

extension SQL.Recording {

    public func script(_ rows: [Row]) {
        state.withLock { $0.results.append(rows) }
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        try scope(.read, body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        try scope(.write, body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        try scope(.rollback, body)
    }

    private func scope<Value, Thrown: Swift.Error>(
        _ scope: Scope,
        _ body: (borrowing Connection) throws(Thrown) -> sending Value
    ) throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        state.withLock { $0.scopes.append(scope) }
        do throws(Thrown) {
            return try body(Connection(database: self))
        } catch {
            throw .body(error)
        }
    }

    func record(_ statement: ISO.`9075`.Rendering) -> [Row] {
        state.withLock { state in
            state.executed.append(statement)
            return state.results.isEmpty ? [] : state.results.removeFirst()
        }
    }
}

extension SQL.Recording {

    public var executed: [ISO.`9075`.Rendering] { state.withLock { $0.executed } }

    public var scopes: [Scope] { state.withLock { $0.scopes } }
}

@available(*, deprecated, renamed: "SQL.Recording")
public typealias TestDatabase = SQL.Recording
