public import ISO_9075_Call_Level_Interface

extension SQL {
    public protocol Loading<Record, Value> {
        associatedtype Record: SQL.Table where Record.QueryOutput == Record
        associatedtype Value

        func values(
            of records: [Record],
            from query: SQL.SelectOf<Record>,
            _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
        ) throws(ISO.`9075`.Error) -> [Value]
    }
}
