import ISO_9075_Call_Level_Interface

extension SQL.Follow {
    /// The actor a stream's followed read listens on: a followed read has a listener on an actor, so that a write can
    /// wait until the listener has handled what it wrote.
    actor Listener {
        func follow<Database: SQL.Follow.Database, Value: Equatable & Sendable, Thrown: Swift::Error>(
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
}
