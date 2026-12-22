public import Cardinal
public import ISO_9075_Call_Level_Interface

extension SQL {
    public struct Related<Record: SQL.Table, Child: SQL.Loading, Key: SQL.Query.Bindable & Hashable>
    where Record.QueryOutput == Record, Key.QueryOutput == Key {
        let child: Child
        let rows: SQL.SelectOf<Child.Record>
        let foreign: SQL.Columns.Stored<Child.Record, Key>
        let key: SQL.Columns.Stored<Record, Key>
        let bound: Cardinal?

        public init(
            _ child: Child,
            in rows: SQL.SelectOf<Child.Record> = Child.Record.all.select(),
            by foreign: (Child.Record.Definition) -> SQL.Columns.Stored<Child.Record, Key>,
            of key: (Record.Definition) -> SQL.Columns.Stored<Record, Key>,
            maximum bound: Cardinal? = nil
        ) {
            self.child = child
            self.rows = rows
            self.foreign = foreign(Child.Record.columns)
            self.key = key(Record.columns)
            self.bound = bound
        }
    }
}

extension SQL.Related {
    public init<Row: SQL.Table>(
        _ rows: SQL.SelectOf<Row>,
        by foreign: (Row.Definition) -> SQL.Columns.Stored<Row, Key>,
        of key: (Record.Definition) -> SQL.Columns.Stored<Record, Key>,
        maximum bound: Cardinal? = nil
    ) where Child == SQL.Own<Row, Row> {
        self.init(SQL.Own(\.self), in: rows, by: foreign, of: key, maximum: bound)
    }
}

extension SQL.Related: SQL.Loading {
    public func values(
        of records: [Record],
        from query: SQL.SelectOf<Record>,
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> [[Child.Value]] {
        guard !records.isEmpty else { return [] }
        let owned = rows.where { _ in foreign.in(query.select { _ in key }) }
        let found =
            if let bound {
                try owned.fetch.all(connection, maximum: bound)
            } else {
                try owned.fetch.all(connection)
            }
        var children: [Key: [Child.Value]] = [:]
        for (record, value) in zip(found, try child.values(of: found, from: owned, connection)) {
            children[record[keyPath: foreign.keyPath], default: []].append(value)
        }
        return records.map { children[$0[keyPath: key.keyPath]] ?? [] }
    }
}
