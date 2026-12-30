public import Cardinal
public import ISO_9075_3
public import SQL

extension SQL.Revision {
    public struct Read<Inner: SQL.Transaction>: SQL.Transaction where Inner.Failure: SQL.Failure {
        public let inner: Inner
        public let revision: SQL.Revision

        public init(_ inner: Inner, at revision: SQL.Revision) {
            self.inner = inner
            self.revision = revision
        }
    }
}

extension SQL.Revision.Read {
    public func run(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Inner.Failure) -> (value: Inner.Value, revision: Cardinal) {
        let value = try inner.run(connection)
        let number = try Inner.Failure.database { () throws(ISO.`9075`.`3`.Error) in try revision.number(in: connection) }
        return (value, number)
    }
}

extension SQL.Revision.Read: Swift.Equatable where Inner: Swift.Equatable {}
extension SQL.Revision.Read: Swift.Hashable where Inner: Swift.Hashable {}
