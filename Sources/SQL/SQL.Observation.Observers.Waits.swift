internal import Synchronization

extension SQL.Observation.Observers {
    public struct Waits: Sendable {
        let observers: SQL.Observation.Observers
    }
}

extension SQL.Observation.Observers.Waits {
    public func observe(_ observer: @escaping @Sendable (SQL.Observation.Wait) -> Void) -> SQL.Observation.Subscription {
        let key = observers.state.withLock { state in
            let key = state.next
            state.next += 1
            state.waits[key] = observer
            return key
        }
        return SQL.Observation.Subscription { [observers] in
            _ = observers.state.withLock { $0.waits.removeValue(forKey: key) }
        }
    }

    nonisolated(nonsending) public func measure<Value: Sendable>(
        _ body: nonisolated(nonsending) () async -> Value
    ) async -> Value {
        guard observers.state.withLock({ !$0.waits.isEmpty }) else { return await body() }
        let elapsed = observers.stopwatch()
        let value = await body()
        let wait = SQL.Observation.Wait(duration: elapsed())
        for observer in observers.state.withLock({ Array($0.waits.values) }) { observer(wait) }
        return value
    }
}
