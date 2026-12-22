public import Cardinal
internal import Synchronization

extension SQL {
    public final class Tally: Sendable {
        // swift-linter:disable:next lock without reason
        // REASON: added to from the workers' threads, which are synchronous, and taken in one short step; no await inside.
        private let sums = Mutex<[String: Sum]>([:])

        public init() {}
    }
}

extension SQL.Tally {
    public func add(_ observation: SQL.Observation) {
        sums.withLock { $0[observation.statement, default: Sum(statement: observation.statement)].add(observation) }
    }

    public func take(_ most: Cardinal) -> [Sum] {
        let taken = sums.withLock { sums in
            defer { sums = [:] }
            return Array(sums.values)
        }
        return Array(taken.sorted { ($0.total, $1.statement) > ($1.total, $0.statement) }.prefix(Int(clamping: most)))
    }
}
