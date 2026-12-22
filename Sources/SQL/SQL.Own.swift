public import ISO_9075_Call_Level_Interface

extension SQL {
    public struct Own<Record: SQL.Table, Value> where Record.QueryOutput == Record {
        let path: KeyPath<Record, Value>

        public init(_ path: KeyPath<Record, Value>) {
            self.path = path
        }
    }
}

extension SQL.Own: SQL.Loading {
    public func values(
        of records: [Record],
        from _: SQL.SelectOf<Record>,
        _: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> [Value] {
        records.map { $0[keyPath: path] }
    }
}
