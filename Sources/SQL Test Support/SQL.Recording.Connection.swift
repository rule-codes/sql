public import ISO_9075_Call_Level_Interface
public import SQL
internal import Synchronization

extension SQL.Recording {
    /// A view of the database that cannot outlive the scope it is lent to.
    public struct Connection: ISO.`9075`.Connection, ~Copyable, ~Escapable {
        let database: SQL.Recording

        @_lifetime(borrow database)
        init(database: borrowing SQL.Recording) {
            self.database = copy database
        }
    }
}

extension SQL.Recording.Connection {
    public var dialect: SQL.Recording.Dialect { SQL.Recording.Dialect() }

    public func execute(_ statement: ISO.`9075`.Rendering) throws(ISO.`9075`.Error) -> Int {
        database.record(statement).count
    }

    public func fetchAll<Value>(
        _ statement: ISO.`9075`.Rendering,
        decode: (SQL.Recording.Row) throws(ISO.`9075`.Error) -> Value
    ) throws(ISO.`9075`.Error) -> [Value] {
        try database.record(statement).map { row throws(ISO.`9075`.Error) in try decode(row) }
    }
}
