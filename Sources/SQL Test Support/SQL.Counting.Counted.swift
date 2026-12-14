import ISO_9075_Call_Level_Interface
import SQL
internal import Synchronization

extension SQL.Counting {
    final class Counted: Sendable {
        let transactions = Atomic<Int>(0)
    }
}

extension SQL.Counting.Counted {
    func add() {
        transactions.add(1, ordering: .relaxed)
    }
}
