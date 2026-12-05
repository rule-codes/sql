public import ISO_9075_Call_Level_Interface
public import SQL
internal import Synchronization

extension SQL.Recording {
    public struct Row: ISO.`9075`.Row, Sendable {
        public let columns: [String]
        public let values: [ISO.`9075`.Value]

        public init(_ pairs: KeyValuePairs<String, ISO.`9075`.Value>) {
            self.columns = pairs.map(\.key)
            self.values = pairs.map(\.value)
        }
    }
}

extension SQL.Recording.Row {
    public func value(at index: Int) throws(ISO.`9075`.Error) -> ISO.`9075`.Value {
        guard values.indices.contains(index) else { throw .decoding("no column at \(index)") }
        return values[index]
    }
}
