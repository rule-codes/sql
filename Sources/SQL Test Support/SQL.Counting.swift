public import ISO_9075_Call_Level_Interface
public import Lock
public import SQL

extension SQL {
    public struct Counting<Base: ISO.`9075`.Database>: ISO.`9075`.Database {
        public let base: Base

        let counted: Lock<Int>

        public init(_ base: Base) {
            self.base = base
            self.counted = Lock(0)
        }
    }
}

extension SQL.Counting {
    public typealias Connection = Base.Connection
}

extension SQL.Counting {
    public var transactions: Int { counted.withLock { $0 } }

    @_disfavoredOverload
    nonisolated(nonsending) public func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        counted.withLock { $0 += 1 }
        return try await base.read(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        counted.withLock { $0 += 1 }
        return try await base.write(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        counted.withLock { $0 += 1 }
        return try await base.withRollback(body)
    }
}

@available(*, deprecated, renamed: "SQL.Counting")
public typealias CountingDatabase<Base: ISO.`9075`.Database> = SQL.Counting<Base>
