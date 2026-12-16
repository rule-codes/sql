public import Cardinal

extension SQL {
    public struct Observation: Sendable, Hashable {
        public let statement: String
        public let rows: Cardinal
        public let duration: Duration

        public init(statement: String, rows: Cardinal, duration: Duration) {
            self.statement = statement
            self.rows = rows
            self.duration = duration
        }
    }
}
