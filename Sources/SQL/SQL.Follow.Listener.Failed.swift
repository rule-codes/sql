import ISO_9075_Call_Level_Interface

extension SQL.Follow.Listener {
    /// An error a body threw. Never equal to another, so each one reaches the listener.
    struct Failed: Equatable, Sendable {
        let error: any Swift::Error
    }
}

extension SQL.Follow.Listener.Failed {
    static func == (lhs: Self, rhs: Self) -> Bool { false }
}
