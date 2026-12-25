public import ISO_9075_3

extension SQL {
    public struct Row: ISO.`9075`.`3`.Row, Sendable {
        public let columns: [String]
        public let values: [ISO.`9075`.`2`.Value]

        public init(_ pairs: KeyValuePairs<String, ISO.`9075`.`2`.Value>) {
            self.columns = pairs.map { $0.key }
            self.values = pairs.map { $0.value }
        }

        public init(_ row: borrowing some ISO.`9075`.`3`.Row & ~Escapable) throws(ISO.`9075`.`3`.Error) {
            let columns = row.columns
            var values: [ISO.`9075`.`2`.Value] = []
            values.reserveCapacity(columns.count)
            for index in columns.indices { values.append(try row.value(at: Ordinal(UInt(index)))) }
            self.columns = columns
            self.values = values
        }
    }
}

extension SQL.Row {
    public func value(at index: Ordinal) throws(ISO.`9075`.`3`.Error) -> ISO.`9075`.`2`.Value {
        guard let position = Int(exactly: index), values.indices.contains(position) else { throw .decoding("no column at \(index)") }
        return values[position]
    }
}

extension SQL.Fetching where Base: SQL.Statement {
    public func rows(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Failure) -> [SQL.Row] {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query) { (row: borrowing _) throws(ISO.`9075`.`3`.Error) in try SQL.Row(row) }
        }
    }
}

extension SQL.Row: Swift.Equatable {}
extension SQL.Row: Swift.Hashable {}
