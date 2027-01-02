public import SQL

extension Laws {
    public struct Stored: ISO.`9075`.`3`.Row, Sendable {
        public let values: [ISO.`9075`.`2`.Value]

        public init(values: [ISO.`9075`.`2`.Value]) { self.values = values }
    }
}

extension Laws.Stored {
    public var columns: [String] { values.indices.map { "column \($0)" } }

    public func value(at index: Ordinal) throws(ISO.`9075`.`3`.Error) -> ISO.`9075`.`2`.Value {
        guard let position = Int(exactly: index), position < values.count else { throw .decoding("no column at \(index)") }
        return values[position]
    }
}
