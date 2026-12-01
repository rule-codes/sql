public import ISO_9075_Call_Level_Interface
public import SQL

extension Revision {
    struct Writing<Inner: Transaction>: Transaction where Inner.Failure: TransactionError {
        let inner: Inner
        let revision: Revision
        let moving: Bool

        func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(Inner.Failure) -> Inner.Value {
            try Inner.Failure.database { () throws(ISO.`9075`.Error) in
                if moving { try revision.move(in: connection) } else { try revision.hold(in: connection) }
            }
            return try inner.run(connection)
        }
    }
}
