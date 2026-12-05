import ISO_9075_Call_Level_Interface

extension SQL.Follow.Read {
    /// Holds the engine's `next`. A class that is not Sendable keeps the sequence with its actor.
    final class Source {
        let next: Next

        init(next: @escaping Next) {
            self.next = next
        }
    }
}
