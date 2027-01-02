internal import Synchronization

extension Laws {
    final class Asked<Context: Sendable>: Sendable {
        private let times = Atomic<Int>(0)
        private let context: Context

        init(_ context: Context) { self.context = context }
    }
}

extension Laws.Asked {
    var count: Int { times.load(ordering: .relaxed) }

    func answer() -> Context {
        times.add(1, ordering: .relaxed)
        return context
    }
}
