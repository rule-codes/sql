public import Cardinal

extension SQL.Observation {
    public struct Bound: Sendable, Hashable {
        public var rows: Cardinal
        public var duration: Duration

        public init(rows: Cardinal = 1000, duration: Duration = .milliseconds(500)) {
            self.rows = rows
            self.duration = duration
        }
    }
}

extension SQL.Observation.Bound {
    public func exceeded(by observation: SQL.Observation) -> Bool {
        observation.rows > rows || observation.duration > duration
    }

    public func line(_ observation: SQL.Observation, database name: String) -> String {
        if let failure = observation.failure {
            return "\(name): a statement failed with \(observation.rows) rows in \(observation.duration): \(observation.statement): \(failure)"
        }
        return "\(name): a statement over its bound of \(rows) rows and \(duration) gave \(observation.rows) rows in \(observation.duration): \(observation.statement)"
    }
}
