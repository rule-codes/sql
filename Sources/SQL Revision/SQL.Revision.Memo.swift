public import Cache
public import Cardinal
public import ISO_9075_Call_Level_Interface
public import Lock
public import SQL

extension SQL.Revision {
    public final class Memo<Key: Hashable & Sendable>: Sendable {
        public let revision: SQL.Revision

        let kept: Lock<Cache<Key, any Sendable>.Versioned<Int>>

        public init(revision: SQL.Revision, capacity: Cardinal = Cardinal(1024)) {
            self.revision = revision
            self.kept = Lock(Cache<Key, any Sendable>.Versioned<Int>(capacity: capacity))
        }
    }
}

extension SQL.Revision.Memo {
    public func value<Reader: ISO.`9075`.Reader, T: SQL.Transaction>(
        of transaction: T,
        for key: Key,
        in database: Reader,
        pinned pin: SQL.Revision.Pin? = nil
    ) async throws(T.Failure) -> T.Value where T.Failure: SQL.TransactionError {
        let number = try await current(in: database, pinned: pin, failing: T.Failure.self)
        if let value = kept.withLock({ $0.value(for: key, at: number) }) as? T.Value { return value }
        let read = try await database.read(SQL.Revision.Read(transaction, at: revision))
        kept.withLock { $0.keep(read.value, for: key, at: read.revision) }
        return read.value
    }

    private func current<Reader: ISO.`9075`.Reader, Failure: SQL.TransactionError>(
        in database: Reader,
        pinned pin: SQL.Revision.Pin?,
        failing: Failure.Type
    ) async throws(Failure) -> Int {
        if let pinned = pin?.number { return pinned }
        let revision = self.revision
        let number: Int
        do throws(ISO.`9075`.Error) {
            number = try await database.read { (connection: borrowing Reader.Connection) throws(ISO.`9075`.Error) -> Int in
                try revision.number(in: connection)
            }
        } catch {
            throw Failure(error)
        }
        return pin?.keep(number) ?? number
    }
}
