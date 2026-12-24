public import ISO_9075_3
public import SQL

extension ISO.`9075`.`3`.Database {
    nonisolated(nonsending) public func write<T: SQL.Transaction>(
        _ transaction: T,
        holding revision: SQL.Revision
    ) async throws(T.Failure) -> T.Value where T.Failure: SQL.Failure {
        try await write(SQL.Revision.Writing(inner: transaction, revision: revision, moving: false))
    }

    nonisolated(nonsending) public func write<T: SQL.Transaction>(
        _ transaction: T,
        moving revision: SQL.Revision
    ) async throws(T.Failure) -> T.Value where T.Failure: SQL.Failure {
        try await write(SQL.Revision.Writing(inner: transaction, revision: revision, moving: true))
    }
}
