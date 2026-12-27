public import Cardinal

extension SQL.Tally {
    public struct Sum: Sendable, Hashable {
        public let statement: String
        public private(set) var count: Cardinal = 0
        public private(set) var failures: Cardinal = 0
        public private(set) var rows: Cardinal = 0
        public private(set) var total: Duration = .zero
        public private(set) var longest: Duration = .zero

        init(statement: String) {
            self.statement = statement
        }
    }
}

extension SQL.Tally.Sum {
    mutating func add(_ observation: SQL.Observation) {
        count = count.add.saturating(1)
        if observation.failure != nil { failures = failures.add.saturating(1) }
        rows = rows.add.saturating(observation.rows)
        total = total.saturating(adding: observation.duration)
        longest = max(longest, observation.duration)
    }
}
