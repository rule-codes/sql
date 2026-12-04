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
    public enum Scope: Hashable, Sendable {
        case read
        case write
        case rollback
    }

    struct State {
        var executed: [ISO.`9075`.Rendering] = []
        var scopes: [Scope] = []
        var results: [[Row]] = []
    }

    public struct Dialect: ISO.`9075`.Dialect {
    }

    public struct Row: ISO.`9075`.Row, Sendable {
        public let columns: [String]
        public let values: [ISO.`9075`.Value]

        public init(_ pairs: KeyValuePairs<String, ISO.`9075`.Value>) {
            self.columns = pairs.map(\.key)
            self.values = pairs.map(\.value)
        }
    }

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

    fileprivate func record(_ statement: ISO.`9075`.Rendering) -> [Row] {
        state.withLock { state in
            state.executed.append(statement)
            return state.results.isEmpty ? [] : state.results.removeFirst()
        }
    }
}

extension SQL.Recording.Dialect {
    public func placeholder(_ offset: Int) -> String { "$\(offset)" }
}

extension SQL.Recording.Row {
    public func value(at index: Int) throws(ISO.`9075`.Error) -> ISO.`9075`.Value {
        guard values.indices.contains(index) else { throw .decoding("no column at \(index)") }
        return values[index]
    }
}

extension SQL.Recording {
    /// A view of the database that cannot outlive the scope it is lent to.
    public struct Connection: ISO.`9075`.Connection, ~Copyable, ~Escapable {
        let database: SQL.Recording

        @_lifetime(borrow database)
        init(database: borrowing SQL.Recording) {
            self.database = copy database
        }
    }
}

extension SQL.Recording.Connection {
    public var dialect: SQL.Recording.Dialect { SQL.Recording.Dialect() }

    public func execute(_ statement: ISO.`9075`.Rendering) throws(ISO.`9075`.Error) -> Int {
        database.record(statement).count
    }

    public func fetchAll<Value>(
        _ statement: ISO.`9075`.Rendering,
        decode: (SQL.Recording.Row) throws(ISO.`9075`.Error) -> Value
    ) throws(ISO.`9075`.Error) -> [Value] {
        try database.record(statement).map { row throws(ISO.`9075`.Error) in try decode(row) }
    }
}

extension SQL.Recording {

    public var executed: [ISO.`9075`.Rendering] { state.withLock { $0.executed } }

    public var scopes: [Scope] { state.withLock { $0.scopes } }
}

@available(*, deprecated, renamed: "SQL.Recording")
public typealias TestDatabase = SQL.Recording
