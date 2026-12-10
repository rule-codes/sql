public import ISO_9075_Call_Level_Interface
public import SQL

extension SQL.Migrator {
    /// Runs multiple schema migrators in order on a shared `database`, each using its own bookkeeping table.
    public static func migrateAll(
        _ migrators: [Self],
        on database: Database
    ) async throws(Error) {
        for migrator in migrators {
            try await migrator.migrate(database)
        }
    }

    /// Runs multiple schema migrators in order inside an existing `connection` / transaction.
    public static func migrateAll(
        _ migrators: [Self],
        in connection: borrowing Database.Connection
    ) throws(ISO.`9075`.Error) {
        for migrator in migrators {
            try migrator.migrate(in: connection)
        }
    }
}
