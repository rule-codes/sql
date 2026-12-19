public import ISO_9075_Call_Level_Interface

extension SQL.Observation {
    public protocol Database: ISO.`9075`.Database {
        func observe(statements observer: @escaping @Sendable (SQL.Observation) -> Void) -> SQL.Observation.Subscription
    }
}
