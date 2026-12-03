public import ISO_9075_Call_Level_Interface
public import SQL

extension SQL {
    public struct Migrator<Database: ISO.`9075`.Database>: Sendable {
        public private(set) var migrations: [SQL.Migration<Database.Connection>]

        /// The table that records which migrations ran. Two schemas that share a database each name their own.
        public let table: ISO.`9075`.Identifier

        public init(_ migrations: [SQL.Migration<Database.Connection>] = [], table: ISO.`9075`.Identifier = Self.defaultTable) {
            self.migrations = migrations
            self.table = table
        }
    }
}

extension SQL.Migrator {
    public enum Error: Swift.Error, Hashable, Sendable {
        case database(ISO.`9075`.Error)
        case migration(name: String, ISO.`9075`.Error)
        case duplicate(name: String)
        case missing(name: String)
    }
}

extension SQL.Migrator {
    public static var defaultTable: ISO.`9075`.Identifier { ISO.`9075`.Identifier("_sql_migrations") }

    public var names: [String] { migrations.map(\.name) }

    public mutating func register(
        _ name: String,
        up: @escaping @Sendable (borrowing Database.Connection) throws(ISO.`9075`.Error) -> Void
    ) {
        migrations.append(SQL.Migration(name: name, up: up))
    }

    public mutating func register(_ migration: SQL.Migration<Database.Connection>) {
        migrations.append(migration)
    }

    public func pending(applied: Set<String>) -> [SQL.Migration<Database.Connection>] {
        migrations.filter { !applied.contains($0.name) }
    }

    /// The first name registered twice, if any.
    public var duplicate: String? {
        var seen: Set<String> = []
        return names.first { !seen.insert($0).inserted }
    }

    /// Runs every migration not yet recorded, in order. A name registered twice is refused before anything runs.
    public func migrate(_ database: Database) async throws(Error) {
        if let duplicate { throw .duplicate(name: duplicate) }
        let applied: Set<String>
        do throws(ISO.`9075`.Error) {
            _ = try await database.execute(bookkeeping)
            applied = try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) -> Set<String> in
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

    /// Runs every migration not yet recorded, in order, on `connection` and inside the caller's transaction: the form
    /// for a caller that holds a connection and cannot suspend. It makes the bookkeeping table first. A name registered
    /// twice fails when it is recorded the second time, so the caller's transaction rolls back.
    public func migrate(in connection: borrowing Database.Connection) throws(ISO.`9075`.Error) {
        _ = try connection.execute(bookkeeping)
        for migration in pending(applied: try applied(in: connection)) {
            try migration.up(connection)
            try record(migration.name, in: connection)
        }
    }

    /// The statement that makes the table recording which migrations ran, where it does not exist yet.
    private var bookkeeping: ISO.`9075`.Fragment {
        """
        CREATE TABLE IF NOT EXISTS \(table) (
            \(quote: "name") TEXT PRIMARY KEY,
            \(quote: "appliedAt") TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
        """
    }

    /// The names of the migrations recorded as applied on `connection`, which must hold the bookkeeping table.
    public func applied(in connection: borrowing Database.Connection) throws(ISO.`9075`.Error) -> Set<String> {
        Set(
            try connection.fetchAll("SELECT \(quote: "name") FROM \(table)") {
                row throws(ISO.`9075`.Error) in
                switch try row.value(named: "name") {
                case .text(let name): name
                case let value: throw .decoding("a migration name, not \(value)")
                }
            }
        )
    }

    /// Records `name` as applied on `connection`, inside the caller's transaction.
    public func record(_ name: String, in connection: borrowing Database.Connection) throws(ISO.`9075`.Error) {
        _ = try connection.execute("INSERT INTO \(table) (\(quote: "name")) VALUES (\(.text(name)))")
    }

    private func apply(_ migration: SQL.Migration<Database.Connection>, to database: Database) async throws(Error) {
        do throws(ISO.`9075`.Error) {
            try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) in
                try migration.up(connection)
                try record(migration.name, in: connection)
            }
        } catch {
            throw .migration(name: migration.name, error)
        }
    }
}
