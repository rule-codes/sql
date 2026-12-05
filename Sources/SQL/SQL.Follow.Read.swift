public import ISO_9075_Call_Level_Interface

extension SQL.Follow {
    /// The answers a followed read gives over time, whatever the engine: one listener's sequence.
    ///
    /// Not Sendable: it stays with the actor that asked for it.
    public struct Read<Value: Sendable>: AsyncSequence {
        let source: Source

        /// A sequence whose iterators call `next`. An engine wraps its own sequence's iterator in it.
        public init(next: @escaping Next) {
            self.source = Source(next: next)
        }
    }
}

extension SQL.Follow.Read {
    public typealias Element = Value

    public typealias Failure = ISO.`9075`.Error

    /// The engine's own `next`, on the listener's isolation.
    public typealias Next = (isolated (any Actor)?) async throws(ISO.`9075`.Error) -> Value?

    public func makeAsyncIterator() -> Iterator { Iterator(source: source) }

}
