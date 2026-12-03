public import ISO_9075_Call_Level_Interface
public import SQL

extension SQL.Revision {
    struct Writing<Inner: SQL.Transaction>: SQL.Transaction where Inner.Failure: SQL.TransactionError {
        let inner: Inner
        let revision: SQL.Revision
        let moving: Bool

        func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(Inner.Failure) -> Inner.Value {
            try Inner.Failure.database { () throws(ISO.`9075`.Error) in
                if moving { try revision.move(in: connection) } else { try revision.hold(in: connection) }
            }
            return try inner.run(connection)
        }
    }
}
