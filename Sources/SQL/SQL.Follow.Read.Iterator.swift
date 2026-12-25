public import ISO_9075_3
public import _Concurrency

extension SQL.Follow.Read {
    public struct Iterator: AsyncIteratorProtocol {
        let source: Source
    }
}

extension SQL.Follow.Read.Iterator {
    public mutating func next() async throws(ISO.`9075`.`3`.Error) -> Value? {
        try await source.next(#isolation)
    }

    public mutating func next(isolation actor: isolated (any Actor)?) async throws(ISO.`9075`.`3`.Error) -> Value? {
        try await source.next(actor)
    }
}
