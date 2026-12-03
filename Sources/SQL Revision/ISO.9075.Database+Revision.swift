public import ISO_9075_Call_Level_Interface
public import SQL

extension ISO.`9075`.Database {
    public nonisolated(nonsending) func write<T: Transaction>(
        _ transaction: T,
        holding revision: Revision
    ) async throws(T.Failure) -> T.Value where T.Failure: TransactionError {
        try await write(Revision.Writing(inner: transaction, revision: revision, moving: false))
    }

    public nonisolated(nonsending) func write<T: Transaction>(
        _ transaction: T,
        moving revision: Revision
    ) async throws(T.Failure) -> T.Value where T.Failure: TransactionError {
        try await write(Revision.Writing(inner: transaction, revision: revision, moving: true))
    }
}
