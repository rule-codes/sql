public import Cardinal
internal import Synchronization

extension SQL.Observation {
    public final class Observers: Sendable {
        // swift-linter:disable:next lock without reason
        // REASON: guards the table of observers while one is added, removed or copied out; no await inside.
        private let state = Mutex<State>(State())
        private let stopwatch: @Sendable () -> @Sendable () -> Duration

        public init<Timer: Clock<Duration>>(clock: Timer = ContinuousClock()) {
            self.stopwatch = {
                let start = clock.now
                return { start.duration(to: clock.now) }
            }
        }
    }
}

extension SQL.Observation.Observers {
    public var isEmpty: Bool { state.withLock { $0.observers.isEmpty } }

    public func observe(_ observer: @escaping @Sendable (SQL.Observation) -> Void) -> SQL.Observation.Subscription {
        let key = state.withLock { state in
            let key = state.next
            state.next += 1
            state.observers[key] = observer
            return key
        }
        return SQL.Observation.Subscription { [self] in
            _ = state.withLock { $0.observers.removeValue(forKey: key) }
        }
    }

    public func emit(_ observation: SQL.Observation) {
        for observer in state.withLock({ Array($0.observers.values) }) { observer(observation) }
    }

    public func measure<Value, Failure: Swift.Error>(
        _ statement: String,
        rows: (Value) -> Cardinal,
        _ body: () throws(Failure) -> Value
    ) throws(Failure) -> Value {
        guard !isEmpty else { return try body() }
        let elapsed = stopwatch()
        let value: Value
        do throws(Failure) {
            value = try body()
        } catch {
            emit(SQL.Observation(statement: statement, rows: 0, duration: elapsed(), failure: "\(error)"))
            throw error
        }
        emit(SQL.Observation(statement: statement, rows: rows(value), duration: elapsed()))
        return value
    }
}
