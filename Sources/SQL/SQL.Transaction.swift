public import ISO_9075_3

extension SQL {
    public protocol Transaction: Sendable {
        associatedtype Value: Sendable
        associatedtype Failure: Swift.Error

        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Failure) -> Value
    }
}

extension ISO.`9075`.`3`.Reader {
    nonisolated(nonsending) public func read<T: SQL.Transaction>(
        _ transaction: T
    ) async throws(T.Failure) -> T.Value where T.Failure: SQL.Failure {
        do throws(ISO.`9075`.`3`.Failure<T.Failure>) {
            return try await read { (connection: borrowing Connection) throws(T.Failure) -> T.Value in
                try transaction.run(connection)
            }
        } catch {
            throw T.Failure(error)
        }
    }

    nonisolated(nonsending) public func read<Value: Sendable, Failure: SQL.Failure>(
        lifting _: Failure.Type,
        _ body: @Sendable (borrowing Connection) throws(Failure) -> Value
    ) async throws(Failure) -> Value {
        do throws(ISO.`9075`.`3`.Failure<Failure>) {
            return try await read { (connection: borrowing Connection) throws(Failure) -> Value in
                try body(connection)
            }
        } catch {
            throw Failure(error)
        }
    }

    nonisolated(nonsending) public func read<Value: Sendable, Failure: SQL.Failure>(
        as _: Failure.Type,
        _ body: @Sendable (borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Value
    ) async throws(Failure) -> Value {
        do throws(ISO.`9075`.`3`.Error) {
            return try await read { (connection: borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Value in
                try body(connection)
            }
        } catch {
            throw Failure(error)
        }
    }

    public var reachable: Bool {
        get async {
            do throws(ISO.`9075`.`3`.Error) {
                try await read { (_: borrowing Connection) throws(ISO.`9075`.`3`.Error) in }
                return true
            } catch {
                return false
            }
        }
    }
}

extension ISO.`9075`.`3`.Database {
    nonisolated(nonsending) public func write<T: SQL.Transaction>(
        _ transaction: T
    ) async throws(T.Failure) -> T.Value where T.Failure: SQL.Failure {
        do throws(ISO.`9075`.`3`.Failure<T.Failure>) {
            return try await write { (connection: borrowing Connection) throws(T.Failure) -> T.Value in
                try transaction.run(connection)
            }
        } catch {
            throw T.Failure(error)
        }
    }

    nonisolated(nonsending) public func write<Value: Sendable, Failure: SQL.Failure>(
        lifting _: Failure.Type,
        _ body: @Sendable (borrowing Connection) throws(Failure) -> Value
    ) async throws(Failure) -> Value {
        do throws(ISO.`9075`.`3`.Failure<Failure>) {
            return try await write { (connection: borrowing Connection) throws(Failure) -> Value in
                try body(connection)
            }
        } catch {
            throw Failure(error)
        }
    }

    nonisolated(nonsending) public func write<Value: Sendable, Failure: SQL.Failure>(
        as _: Failure.Type,
        _ body: @Sendable (borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Value
    ) async throws(Failure) -> Value {
        do throws(ISO.`9075`.`3`.Error) {
            return try await write { (connection: borrowing Connection) throws(ISO.`9075`.`3`.Error) -> Value in
                try body(connection)
            }
        } catch {
            throw Failure(error)
        }
    }
}
