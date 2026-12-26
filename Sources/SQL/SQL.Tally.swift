public import Cardinal
internal import Synchronization

extension SQL {
    public final class Tally: Sendable {
        // swift-linter:disable:next lock without reason
        // REASON: added to from the workers' threads, which are synchronous, and taken in one short step; no await inside.
        private let sums = Mutex(Sums())

        public init() {}
    }
}

extension SQL.Tally {
    public func add(_ observation: SQL.Observation) {
        sums.withLock { $0.statements[observation.statement, default: Sum(statement: observation.statement)].add(observation) }
    }

    public func add(waiting duration: Duration) {
        sums.withLock { $0.waits.add(duration) }
    }

    public func take(_ most: Cardinal) -> [Sum] {
        Array(drain().statements.prefix(Int(clamping: most)))
    }

    func drain() -> (statements: [Sum], waits: Waits) {
        let taken = sums.withLock { sums in
            defer { sums = Sums() }
            return sums
        }
        return (taken.statements.values.sorted { ($0.total, $1.statement) > ($1.total, $0.statement) }, taken.waits)
    }
}
