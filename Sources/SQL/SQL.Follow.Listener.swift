import ISO_9075_3
import _Concurrency

extension SQL.Follow {
    actor Listener {}
}

extension SQL.Follow.Listener {
    func follow<Database: SQL.Follow.Database, Value: Equatable & Sendable, Thrown: Swift::Error>(
        _ database: Database,
        _ body: @escaping @Sendable (borrowing Database.Connection) throws(Thrown) -> Value,
        into continuation: AsyncThrowingStream<Value, any Swift::Error>.Continuation
    ) async {
        do throws(ISO.`9075`.`3`.Error) {
            let answers = try await database.follow(on: self) {
                (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Answer<Value> in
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

}
