public import SQL

extension SQL.Transaction where Failure: SQL.Failure {
    public func run(_ connection: borrowing some SQL.Connection, holding revision: SQL.Revision) throws(Failure) -> Value {
        try SQL.Revision.Writing(inner: self, revision: revision, moving: false).run(connection)
    }

    public func run(_ connection: borrowing some SQL.Connection, moving revision: SQL.Revision) throws(Failure) -> Value {
        try SQL.Revision.Writing(inner: self, revision: revision, moving: true).run(connection)
    }
}
