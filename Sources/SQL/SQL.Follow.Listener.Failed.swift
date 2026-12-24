import ISO_9075_3

extension SQL.Follow.Listener {
    struct Failed: Equatable, Sendable {
        let error: any Swift::Error
    }
}

extension SQL.Follow.Listener.Failed {
    static func == (lhs: Self, rhs: Self) -> Bool { false }
}
