public import ISO_9075_Call_Level_Interface
public import SQL
internal import Synchronization

extension SQL {
    public struct Counting<Base: ISO.`9075`.Database>: ISO.`9075`.Database {
        public let base: Base

        let counted: Counted

        public init(_ base: Base) {
            self.base = base
            self.counted = Counted()
        }
    }
}

extension SQL.Counting {
    public typealias Connection = Base.Connection
}

extension SQL.Counting {
    public var transactions: Int { counted.transactions.load(ordering: .relaxed) }

    @_disfavoredOverload
    nonisolated(nonsending) public func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        counted.add()
        return try await base.read(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        counted.add()
        return try await base.write(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        counted.add()
        return try await base.withRollback(body)
    }
}
