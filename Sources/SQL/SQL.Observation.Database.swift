public import ISO_9075_3

extension SQL.Observation {
    public protocol Database: ISO.`9075`.`3`.Database {
        func observe(statements observer: @escaping @Sendable (SQL.Observation) -> Void) -> SQL.Observation.Subscription
    }
}

extension SQL.Observation.Database {
    public func log(
        over bound: SQL.Observation.Bound,
        database name: String,
        to write: @escaping @Sendable (String) -> Void
    ) -> SQL.Observation.Subscription {
        observe(statements: { observation in
            if observation.failure != nil || bound.exceeded(by: observation) { write(bound.line(observation, database: name)) }
        })
    }
}
