public import SQL

extension Laws {
    public static func transaction<Transaction: SQL.Transaction, Database: ISO.`9075`.`3`.Database>(
        _ transaction: Transaction,
        on database: Database
    ) async -> [Violation] {
        let collector = Collector()
        collector.expect(
            "a transaction that runs again on the same rows gives the same answer",
            await outcome(of: transaction, on: database),
            await outcome(of: transaction, on: database)
        )
        return collector.violations
    }

    public static func failure<Failure: SQL.Failure & Equatable>(_ error: ISO.`9075`.`3`.Error, apartFrom own: Failure) async -> [Violation] {
        let collector = Collector()
        let database = SQL.Recording()
        database.fail(error)
        let lost = await failure { () async throws(Failure) in
            try await database.write(lifting: Failure.self) { (_: borrowing SQL.Recording.Connection) throws(Failure) in }
        }
        let refused = await failure { () async throws(Failure) in
            try await database.write(lifting: Failure.self) { (_: borrowing SQL.Recording.Connection) throws(Failure) in throw own }
        }
        collector.expect("an error of the database is told as the failure made from it", lost, Failure(error))
        collector.expect("a body's own failure is told as it is", refused, own)
        collector.expect("an error of the database is no failure of the body", lost == refused, false)
        return collector.violations
    }

    static func outcome<Transaction: SQL.Transaction, Database: ISO.`9075`.`3`.Database>(
        of transaction: Transaction,
        on database: Database
    ) async -> String {
        do throws(ISO.`9075`.`3`.Failure<Transaction.Failure>) {
            let value = try await database.withRollback { (connection: borrowing Database.Connection) throws(Transaction.Failure) -> Transaction.Value in
                try transaction.run(connection)
            }
            return "\(value)"
        } catch {
            return "\(error)"
        }
    }
}
