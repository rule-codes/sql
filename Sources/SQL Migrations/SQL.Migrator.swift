public import ISO_9075_3
public import SQL

extension SQL {
    public struct Migrator<Database: ISO.`9075`.`3`.Database>: Sendable {
        public private(set) var migrations: [SQL.Migration<Database.Connection>]

        public let table: ISO.`9075`.`2`.Identifier

        public init(_ migrations: [SQL.Migration<Database.Connection>] = [], table: ISO.`9075`.`2`.Identifier = Self.defaultTable) {
            self.migrations = migrations
            self.table = table
        }
    }
}

extension SQL.Migrator {
    public static var defaultTable: ISO.`9075`.`2`.Identifier { ISO.`9075`.`2`.Identifier("_sql_migrations") }

    public var names: [String] { migrations.map { $0.name } }

    public mutating func register(
        _ name: String,
        up: @escaping @Sendable (borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Void
    ) {
        migrations.append(SQL.Migration(name: name, up: up))
    }

    public mutating func register(_ name: String, statements: [SQL.Expression<Void>]) {
        migrations.append(SQL.Migration(name: name, statements: statements))
    }

    public mutating func register(_ migration: SQL.Migration<Database.Connection>) {
        migrations.append(migration)
    }

    public func pending(applied: Set<String>) -> [SQL.Migration<Database.Connection>] {
        migrations.filter { !applied.contains($0.name) }
    }

    public var duplicate: String? {
        var seen: Set<String> = []
        return migrations.first { !seen.insert($0.name).inserted }?.name
    }

    public func migrate(_ database: Database) async throws(Error) {
        if let duplicate { throw .duplicate(name: duplicate) }
        let applied: Set<String>
        do throws(ISO.`9075`.`3`.Error) {
            _ = try await database.execute(bookkeeping)
            applied = try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Set<String> in
                try self.applied(in: connection)
            }
        } catch {
            throw .database(error)
        }
        for migration in pending(applied: applied) {
            try await apply(migration, to: database)
        }
    }

    public func migrate(_ database: Database, before name: String) async throws(Error) {
        guard names.contains(name) else { throw .missing(name: name) }
        try await SQL.Migrator(Array(migrations.prefix { $0.name != name }), table: table).migrate(database)
    }

    public func migrate(in connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) {
        _ = try connection.execute(bookkeeping)
        for migration in pending(applied: try applied(in: connection)) {
            try migration.up(connection)
            try record(migration.name, in: connection)
        }
    }

    private var bookkeeping: ISO.`9075`.`2`.Fragment {
        """
        CREATE TABLE IF NOT EXISTS \(table) (
            \(quote: "name") TEXT PRIMARY KEY,
            \(quote: "appliedAt") TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
        """
    }

    public func applied(in connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Set<String> {
        Set(
            try connection.fetchAll("SELECT \(quote: "name") FROM \(table)") {
                row throws(ISO.`9075`.`3`.Error) in
                switch try row.value(named: "name") {
                case .text(let name): name
                case let value: throw .decoding("a migration name, not \(value)")
                }
            }
        )
    }

    public func record(_ name: String, in connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) {
        _ = try connection.execute("INSERT INTO \(table) (\(quote: "name")) VALUES (\(.text(name)))")
    }

    private func apply(_ migration: SQL.Migration<Database.Connection>, to database: Database) async throws(Error) {
        do throws(ISO.`9075`.`3`.Failure<ISO.`9075`.`3`.Error>) {
            try await database.alter { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
                try migration.up(connection)
                try record(migration.name, in: connection)
            }
        } catch {
            throw .migration(name: migration.name, error.error)
        }
    }
}

extension SQL.Migrator {
    public static func migrate(
        all migrators: [Self],
        on database: Database
    ) async throws(Error) {
        for migrator in migrators {
            try await migrator.migrate(database)
        }
    }

    public static func migrate(
        all migrators: [Self],
        in connection: borrowing Database.Connection
    ) throws(ISO.`9075`.`3`.Error) {
        for migrator in migrators {
            try migrator.migrate(in: connection)
        }
    }
}
