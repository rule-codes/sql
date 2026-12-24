import ISO_9075_3

extension SQL.Follow.Listener {
    enum Answer<Value: Equatable & Sendable>: Equatable, Sendable {
        case value(Value)
        case failed(Failed)
    }
}
