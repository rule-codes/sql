internal import Synchronization

extension SQL.Observation {
    public final class Subscription: Sendable {
        private let ending: @Sendable () -> Void
        private let ended = Atomic<Bool>(false)

        init(ending: @escaping @Sendable () -> Void) {
            self.ending = ending
        }

        deinit {
            cancel()
        }
    }
}

extension SQL.Observation.Subscription {
    public func cancel() {
        guard !ended.exchange(true, ordering: .acquiringAndReleasing) else { return }
        ending()
    }
}
