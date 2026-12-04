import ISO_9075_Call_Level_Interface

extension SQL.Follow.Listener {
    /// What a followed read gave: its value, or the error its body threw.
    enum Answer<Value: Equatable & Sendable>: Equatable, Sendable {
        case value(Value)
        case failed(Failed)
    }
}
