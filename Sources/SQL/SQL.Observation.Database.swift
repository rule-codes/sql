public import ISO_9075_3

extension SQL.Observation {
    public protocol Database: ISO.`9075`.`3`.Database {
        func observe(statements observer: @escaping @Sendable (SQL.Observation) -> Void) -> SQL.Observation.Subscription
    }
}
