public import ISO_9075_3

extension SQL {
    public struct Awaited<Base: ISO.`9075`.`3`.Database>: Sendable {
        let base: @Sendable () async -> Base?

        public init(_ base: @escaping @Sendable () async -> Base?) {
            self.base = base
        }
    }
}

extension SQL.Awaited: ISO.`9075`.`3`.Database {
    public typealias Connection = Base.Connection

    @_disfavoredOverload
    nonisolated(nonsending) public func read<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        guard let base = await base() else { throw .database(.connection("the database is not there yet")) }
        return try await base.read(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func write<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        guard let base = await base() else { throw .database(.connection("the database is not there yet")) }
        return try await base.write(body)
    }

    @_disfavoredOverload
    nonisolated(nonsending) public func withRollback<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        guard let base = await base() else { throw .database(.connection("the database is not there yet")) }
        return try await base.withRollback(body)
    }

    nonisolated(nonsending) public func alter<Value, Thrown: Swift.Error>(
        _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        guard let base = await base() else { throw .database(.connection("the database is not there yet")) }
        return try await base.alter(body)
    }
}
