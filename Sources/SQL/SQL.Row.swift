public import ISO_9075_Call_Level_Interface

extension SQL {
    public struct Row: ISO.`9075`.Row, Sendable {
        public let columns: [String]
        public let values: [ISO.`9075`.Value]

        public init(_ pairs: KeyValuePairs<String, ISO.`9075`.Value>) {
            self.columns = pairs.map(\.key)
            self.values = pairs.map(\.value)
        }

        public init(_ row: borrowing some ISO.`9075`.Row & ~Escapable) throws(ISO.`9075`.Error) {
            let columns = row.columns
            var values: [ISO.`9075`.Value] = []
            values.reserveCapacity(columns.count)
            for index in columns.indices { values.append(try row.value(at: index)) }
            self.columns = columns
            self.values = values
        }
    }
}

extension SQL.Row {
    public func value(at index: Int) throws(ISO.`9075`.Error) -> ISO.`9075`.Value {
        guard values.indices.contains(index) else { throw .decoding("no column at \(index)") }
        return values[index]
    }
}

extension SQL.Fetching where Base: SQL.Statement {
    public func rows(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> [SQL.Row] {
        try connection.fetchAll(base.query) { (row: borrowing _) throws(ISO.`9075`.Error) in try SQL.Row(row) }
    }
}
