import Cardinal
internal import Synchronization

extension SQL.Observation.Observers {
    struct State: ~Copyable {
        var next: UInt64 = 0
        var observers: [UInt64: @Sendable (SQL.Observation) -> Void] = [:]
        var waits: [UInt64: @Sendable (SQL.Observation.Wait) -> Void] = [:]
    }
}
