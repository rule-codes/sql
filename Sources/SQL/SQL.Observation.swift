public import Cardinal

extension SQL {
    public struct Observation: Sendable, Hashable {
        public let statement: String
        public let rows: Cardinal
        public let duration: Duration
        public let failure: String?

        public init(statement: String, rows: Cardinal, duration: Duration, failure: String? = nil) {
            self.statement = statement
            self.rows = rows
            self.duration = duration
            self.failure = failure
        }
    }
}
