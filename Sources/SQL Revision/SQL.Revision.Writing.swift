import ISO_9075_3
public import SQL

extension SQL.Revision {
    struct Writing<Inner: SQL.Transaction>: SQL.Transaction where Inner.Failure: SQL.Failure {
        let inner: Inner
        let revision: SQL.Revision
        let moving: Bool
    }
}

extension SQL.Revision.Writing {
    func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Inner.Failure) -> Inner.Value {
        try Inner.Failure.database { () throws(ISO.`9075`.`3`.Error) in
            if moving { try revision.move(in: connection) } else { try revision.hold(in: connection) }
        }
        return try inner.run(connection)
    }
}
