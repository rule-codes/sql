public import ISO_9075_Call_Level_Interface

extension SQL {
    /// A database that follows a read: it gives the read's answer now, and again after each commit that changes it.
    ///
    /// ISO 9075 has no such thing, so it is not in the call-level interface. An engine that can follow a read conforms;
    /// one that cannot does not, and a store that needs it says so in its constraint.
    public protocol FollowingDatabase: ISO.`9075`.Database {
        /// Follows the answer `body` reads, for a listener on `isolation`.
        ///
        /// Returns once the current answer is in, as the sequence's first element, or throws the error reading it gave.
        /// After that the sequence yields the answer each later commit leaves, in commit order; a commit that leaves the
        /// answer equal yields nothing. `body` must only read.
        ///
        /// Call ``observe(isolation:_:)``, which takes the caller's isolation by default.
        func follow<Value: Equatable & Sendable>(
            on isolation: isolated any Actor,
            _ body: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.Error) -> Value
        ) async throws(ISO.`9075`.Error) -> SQL.FollowedRead<Value>
    }
}

extension SQL.FollowingDatabase {
    /// Follows the answer `body` reads, for a listener on the caller's actor. A caller on no actor does not compile:
    /// a listener is on an actor, so that a write can wait until the listener has handled what it wrote.
    @_disfavoredOverload
    public func observe<Value: Equatable & Sendable>(
        isolation: isolated any Actor = #isolation,
        _ body: @escaping @Sendable (borrowing Connection) throws(ISO.`9075`.Error) -> Value
    ) async throws(ISO.`9075`.Error) -> SQL.FollowedRead<Value> {
        try await follow(on: isolation, body)
    }
}

extension SQL {
    /// The answers a followed read gives over time, whatever the engine: one listener's sequence.
    ///
    /// Not Sendable: it stays with the actor that asked for it.
    public struct FollowedRead<Value: Sendable>: AsyncSequence {
        public typealias Element = Value
        public typealias Failure = ISO.`9075`.Error

        /// The engine's own `next`, on the listener's isolation.
        public typealias Next = (isolated (any Actor)?) async throws(ISO.`9075`.Error) -> Value?

        let source: Source

        /// A sequence whose iterators call `next`. An engine wraps its own sequence's iterator in it.
        public init(next: @escaping Next) {
            self.source = Source(next: next)
        }

        public func makeAsyncIterator() -> Iterator { Iterator(source: source) }

        public struct Iterator: AsyncIteratorProtocol {
            let source: Source

            public mutating func next() async throws(ISO.`9075`.Error) -> Value? {
                try await source.next(#isolation)
            }

            public mutating func next(isolation actor: isolated (any Actor)?) async throws(ISO.`9075`.Error) -> Value? {
                try await source.next(actor)
            }
        }

        /// Holds the engine's `next`. A class that is not Sendable keeps the sequence with its actor.
        final class Source {
            let next: Next

            init(next: @escaping Next) {
                self.next = next
            }
        }
    }
}

// MARK: - A followed read as a stream

extension SQL.FollowingDatabase {
    /// The answer `body` reads now, and again after each commit that changes it, for a caller on no actor.
    ///
    /// `body` may throw any error. The stream ends with the error `body` throws, as it threw it, and with the
    /// database's own error when the read cannot be followed. It ends without one when its task is cancelled or the
    /// stream is let go.
    public func following<Value: Equatable & Sendable, Thrown: Swift::Error>(
        _ body: @escaping @Sendable (borrowing Connection) throws(Thrown) -> Value
    ) -> AsyncThrowingStream<Value, any Swift::Error> {
        AsyncThrowingStream { continuation in
            let listener = FollowedReadListener()
            let task = Task { await listener.follow(self, body, into: continuation) }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

/// The actor a stream's followed read listens on: a followed read has a listener on an actor, so that a write can
/// wait until the listener has handled what it wrote.
actor FollowedReadListener {
    func follow<Database: SQL.FollowingDatabase, Value: Equatable & Sendable, Thrown: Swift::Error>(
        _ database: Database,
        _ body: @escaping @Sendable (borrowing Database.Connection) throws(Thrown) -> Value,
        into continuation: AsyncThrowingStream<Value, any Swift::Error>.Continuation
    ) async {
        do throws(ISO.`9075`.Error) {
            let answers = try await database.follow(on: self) {
                (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) -> Answer<Value> in
                do throws(Thrown) {
                    return .value(try body(connection))
                } catch {
                    return .failed(Failed(error: error))
                }
            }
            for try await answer in answers {
                switch answer {
                case .value(let value): continuation.yield(value)
                case .failed(let failed):
                    continuation.finish(throwing: failed.error)
                    return
                }
            }
            continuation.finish()
        } catch {
            continuation.finish(throwing: error)
        }
    }

    /// What a followed read gave: its value, or the error its body threw.
    enum Answer<Value: Equatable & Sendable>: Equatable, Sendable {
        case value(Value)
        case failed(Failed)
    }

    /// An error a body threw. Never equal to another, so each one reaches the listener.
    struct Failed: Equatable, Sendable {
        let error: any Swift::Error

        static func == (lhs: Self, rhs: Self) -> Bool { false }
    }
}
