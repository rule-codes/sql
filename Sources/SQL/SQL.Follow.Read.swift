public import ISO_9075_3
public import _Concurrency

extension SQL.Follow {
    public struct Read<Value: Sendable>: AsyncSequence {
        let source: Source

        public init(next: @escaping Next) {
            self.source = Source(next: next)
        }
    }
}

extension SQL.Follow.Read {
    public typealias Element = Value

    public typealias Failure = ISO.`9075`.`3`.Error

    public typealias Next = (isolated (any Actor)?) async throws(ISO.`9075`.`3`.Error) -> Value?

    public func makeAsyncIterator() -> Iterator { Iterator(source: source) }

}
