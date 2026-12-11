public import ISO_9075_Call_Level_Interface

extension SQL.Follow {
    public protocol Database: ISO.`9075`.Database {
        func follow<Value: Equatable & Sendable>(
            on isolation: isolated any Actor,
            _ body: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.Error) -> Value
        ) async throws(ISO.`9075`.Error) -> SQL.Follow.Read<Value>
    }
}

extension SQL.Follow.Database {
    @_disfavoredOverload
    public func observe<Value: Equatable & Sendable>(
        isolation: isolated any Actor = #isolation,
        _ body: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.Error) -> Value
    ) async throws(ISO.`9075`.Error) -> SQL.Follow.Read<Value> {
        try await follow(on: isolation, body)
    }
}

extension SQL.Follow.Database {
    public func following<Value: Equatable & Sendable, Thrown: Swift::Error>(
        _ body: @escaping @Sendable (borrowing Connection) throws(Thrown) -> Value
    ) -> AsyncThrowingStream<Value, any Swift::Error> {
        AsyncThrowingStream { continuation in
            let listener = SQL.Follow.Listener()
            let task = Task { await listener.follow(self, body, into: continuation) }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Follow.Database")
    public typealias FollowingDatabase = SQL.Follow.Database

    @available(*, deprecated, renamed: "SQL.Follow.Read")
    public typealias FollowedRead<Value> = SQL.Follow.Read<Value>
}
