public import SQL
import SQL_Revision
import Synchronization

extension Laws {
    public static func violations(observing database: some SQL.Observation.Database) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let violations = Collector()
        // SAFETY: the observer runs on the thread that executes the statement, and the law reads after every statement ran; no await inside.
        let observed = Mutex<[SQL.Observation]>([])
        let subscription = database.observe(statements: { observation in observed.withLock { $0.append(observation) } })
        let create = #"CREATE TABLE "sql_observation_laws" ("id" INTEGER PRIMARY KEY)"#
        let insert = #"INSERT INTO "sql_observation_laws" ("id") VALUES (1), (2)"#
        let all = #"SELECT "id" FROM "sql_observation_laws" ORDER BY "id""#
        let one = #"SELECT "id" FROM "sql_observation_laws" WHERE "id" = 2"#
        let missing = #"SELECT "id" FROM "sql_observation_laws_missing""#
        try await database.withRollback { connection throws(ISO.`9075`.`3`.Error) in
            _ = try connection.execute(ISO.`9075`.`2`.Fragment(create))
            _ = try connection.execute(ISO.`9075`.`2`.Fragment(insert))
            _ = try connection.fetchAll(ISO.`9075`.`2`.Fragment(all)) { _ throws(ISO.`9075`.`3`.Error) in () }
            _ = try connection.fetchOne(ISO.`9075`.`2`.Fragment(one)) { _ throws(ISO.`9075`.`3`.Error) in () }
        }
        let failed = await absent {
            () async throws(ISO.`9075`.`3`.Error) in
            try await database.read { connection throws(ISO.`9075`.`3`.Error) in
                _ = try connection.fetchAll(ISO.`9075`.`2`.Fragment(missing)) { _ throws(ISO.`9075`.`3`.Error) in () }
            }
        }
        violations.expect("a statement that does not exist fails", failed, true)
        subscription.cancel()
        _ = try await database.read { connection throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll("SELECT 1") { _ throws(ISO.`9075`.`3`.Error) in () }
        }

        let observations = observed.withLock { $0 }
        violations.expect(
            "an engine emits one observation per executed statement, in their order",
            observations.map(\.statement),
            [create, insert, all, one, missing]
        )
        violations.expect(
            "an observation of a statement that changed rows counts them",
            observations.first { $0.statement == insert }?.rows,
            Cardinal(2)
        )
        violations.expect(
            "an observation of a statement that returned rows counts them",
            observations.first { $0.statement == all }?.rows,
            Cardinal(2)
        )
        violations.expect(
            "an observation of a failed statement holds its failure, and only that one",
            observations.map { $0.failure != nil },
            [false, false, false, false, true]
        )
        violations.expect("a cancelled subscription is told nothing", observations.contains { $0.statement == "SELECT 1" }, false)
        return violations.violations
    }
}
