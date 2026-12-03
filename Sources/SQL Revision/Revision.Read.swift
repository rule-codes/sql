public import ISO_9075_Call_Level_Interface
public import SQL

extension Revision {
    public struct Read<Inner: Transaction>: Transaction where Inner.Failure: TransactionError {
        public let inner: Inner
        public let revision: Revision

        public init(_ inner: Inner, at revision: Revision) {
            self.inner = inner
            self.revision = revision
        }

        public func run(
            _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
        ) throws(Inner.Failure) -> (value: Inner.Value, revision: Int) {
            let value = try inner.run(connection)
            let number = try Inner.Failure.database { () throws(ISO.`9075`.Error) in try revision.number(in: connection) }
            return (value, number)
        }
    }
}
