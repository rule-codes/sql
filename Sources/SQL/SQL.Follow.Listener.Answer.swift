import ISO_9075_Call_Level_Interface

extension SQL.Follow.Listener {
    enum Answer<Value: Equatable & Sendable>: Equatable, Sendable {
        case value(Value)
        case failed(Failed)
    }
}
