public import ISO_9075_Call_Level_Interface

extension SQL {
    public protocol Transaction: Sendable {
        associatedtype Value: Sendable
        associatedtype Failure: Swift.Error

        func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(Failure) -> Value
    }
}

extension ISO.`9075`.Reader {
    public nonisolated(nonsending) func read<T: SQL.Transaction>(
        _ transaction: T
    ) async throws(T.Failure) -> T.Value where T.Failure: SQL.TransactionError {
        do throws(ISO.`9075`.Failure<T.Failure>) {
            return try await read { (connection: borrowing Connection) throws(T.Failure) -> T.Value in
                try transaction.run(connection)
            }
        } catch {
            throw T.Failure(error)
        }
    }

    public var reachable: Bool {
        get async {
            do throws(ISO.`9075`.Error) {
                try await read { (_: borrowing Connection) throws(ISO.`9075`.Error) in }
                return true
            } catch {
                return false
            }
        }
    }
}

extension ISO.`9075`.Database {
    public nonisolated(nonsending) func write<T: SQL.Transaction>(
        _ transaction: T
    ) async throws(T.Failure) -> T.Value where T.Failure: SQL.TransactionError {
        do throws(ISO.`9075`.Failure<T.Failure>) {
            return try await write { (connection: borrowing Connection) throws(T.Failure) -> T.Value in
                try transaction.run(connection)
            }
        } catch {
            throw T.Failure(error)
        }
    }
}
