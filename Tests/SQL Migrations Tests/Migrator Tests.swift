import ISO_9075_Call_Level_Interface
import SQL
import SQL_Migrations
import SQL_Test_Support
import Testing

enum `Migrator Tests` {}

extension `Migrator Tests` {
    @Suite struct `Registering migrations` {
        @Test func `migrations keep their registration order`() {
            var migrator = SQL.Migrator<SQL.Recording>()
            migrator.register("v1") { _ in }
            migrator.register(SQL.Migration(name: "v2") { _ in })
            #expect(migrator.names == ["v1", "v2"])
        }

        @Test func `pending leaves out the applied ones, in order`() {
            let migrator = SQL.Migrator<SQL.Recording>(["a", "b", "c", "d"].map { name in SQL.Migration(name: name) { _ in } })
            #expect(migrator.pending(applied: ["a", "c"]).map(\.name) == ["b", "d"])
        }
    }
}

extension `Migrator Tests` {
    @Suite struct `Migrating a database` {
        @Test func `the bookkeeping table comes first, then each migration is recorded`() async throws {
            let database = SQL.Recording()
            try await SQL.Migrator<SQL.Recording>(["v1", "v2"].map { name in SQL.Migration(name: name) { _ in } }).migrate(database)
            let executed = database.executed
            #expect(executed.first?.sql.hasPrefix(#"CREATE TABLE IF NOT EXISTS "_sql_migrations""#) == true)
            #expect(executed.dropFirst().first?.sql == #"SELECT "name" FROM "_sql_migrations""#)
            #expect(executed.dropFirst(2).map(\.values) == [[.text("v1")], [.text("v2")]])
            #expect(database.scopes == [.write, .read, .write, .write])
        }

        @Test func `applied migrations are skipped`() async throws {
            let database = SQL.Recording()
            database.script([])
            database.script([SQL.Recording.Row(["name": .text("v1")])])
            try await SQL.Migrator<SQL.Recording>(["v1", "v2"].map { name in SQL.Migration(name: name) { _ in } }).migrate(database)
            #expect(database.executed.dropFirst(2).map(\.values) == [[.text("v2")]])
        }

        @Test func `a name registered twice is refused before the database is touched`() async {
            let database = SQL.Recording()
            var migrator = SQL.Migrator<SQL.Recording>()
            migrator.register("v1") { _ in }
            migrator.register("v2") { _ in }
            migrator.register("v1") { _ in }
            #expect(migrator.duplicate == "v1")
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.duplicate(name: "v1")) {
                try await migrator.migrate(database)
            }
            #expect(database.executed.isEmpty)
        }

        @Test func `migrating before a name runs only the migrations registered before it`() async throws {
            let database = SQL.Recording()
            try await SQL.Migrator<SQL.Recording>(["v1", "v2", "v3"].map { name in SQL.Migration(name: name) { _ in } }).migrate(database, before: "v2")
            #expect(database.executed.dropFirst(2).map(\.values) == [[.text("v1")]])
        }

        @Test func `migrating before a name not registered is refused before the database is touched`() async {
            let database = SQL.Recording()
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.missing(name: "v9")) {
                try await SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }]).migrate(database, before: "v9")
            }
            #expect(database.executed.isEmpty)
        }

        @Test func `a migrator that names its own table keeps its records there`() async throws {
            let database = SQL.Recording()
            try await SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.Identifier("_identity_migrations")).migrate(database)
            #expect(database.executed.first?.sql.hasPrefix(#"CREATE TABLE IF NOT EXISTS "_identity_migrations""#) == true)
            #expect(database.executed.dropFirst().first?.sql == #"SELECT "name" FROM "_identity_migrations""#)
            #expect(database.executed.last?.sql.hasPrefix(#"INSERT INTO "_identity_migrations""#) == true)
        }

        @Test func `a failing migration names itself and is not recorded`() async {
            let database = SQL.Recording()
            let migrator = SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ throws(ISO.`9075`.Error) in throw .execution("boom") }])
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.migration(name: "v1", .execution("boom"))) {
                try await migrator.migrate(database)
            }
            #expect(database.executed.count == 2)
        }
    }
}

extension `Migrator Tests` {
    @Suite struct `Migrating on a connection` {
        @Test func `one transaction holds the bookkeeping table and every pending migration`() async throws {
            let database = SQL.Recording()
            database.script([])
            database.script([SQL.Recording.Row(["name": .text("v1")])])
            let migrator = SQL.Migrator<SQL.Recording>(["v1", "v2", "v3"].map { name in SQL.Migration(name: name) { _ in } })
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.Error) in
                try migrator.migrate(in: connection)
            }
            #expect(database.scopes == [.write])
            #expect(database.executed.first?.sql.hasPrefix(#"CREATE TABLE IF NOT EXISTS "_sql_migrations""#) == true)
            #expect(database.executed.dropFirst().first?.sql == #"SELECT "name" FROM "_sql_migrations""#)
            #expect(database.executed.dropFirst(2).map(\.values) == [[.text("v2")], [.text("v3")]])
        }

        @Test func `a failing migration stops the run and is not recorded`() async {
            let database = SQL.Recording()
            let migrator = SQL.Migrator<SQL.Recording>([
                SQL.Migration(name: "v1") { _ throws(ISO.`9075`.Error) in throw .execution("boom") },
                SQL.Migration(name: "v2") { _ in },
            ])
            await #expect(throws: (any Swift.Error).self) {
                try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.Error) in
                    try migrator.migrate(in: connection)
                }
            }
            #expect(database.executed.count == 2)
        }
    }
}

extension `Migrator Tests` {
    @Suite struct `Reading the bookkeeping` {
        @Test func `applied reads every recorded name`() async throws {
            let database = SQL.Recording()
            database.script([SQL.Recording.Row(["name": .text("v1")]), SQL.Recording.Row(["name": .text("v2")])])
            let applied = try await database.read { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.Error) in
                try SQL.Migrator<SQL.Recording>().applied(in: connection)
            }
            #expect(applied == ["v1", "v2"])
            #expect(database.executed.first?.sql == #"SELECT "name" FROM "_sql_migrations""#)
        }

        @Test func `record inserts the name in the caller's transaction`() async throws {
            let database = SQL.Recording()
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.Error) in
                try SQL.Migrator<SQL.Recording>().record("v3", in: connection)
            }
            #expect(database.executed.map(\.values) == [[.text("v3")]])
            #expect(database.executed.first?.sql.hasPrefix(#"INSERT INTO "_sql_migrations""#) == true)
        }
    }
}

extension `Migrator Tests` {
    @Suite struct `Locking migrations` {
        static func migrator(_ statements: [String: ISO.`9075`.Fragment]) -> SQL.Migrator<SQL.Recording> {
            SQL.Migrator<SQL.Recording>(
                statements.keys.sorted().map { name in
                    let statement = statements[name] ?? ""
                    return SQL.Migration(name: name) { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.Error) in
                        _ = try connection.execute(statement)
                    }
                }
            )
        }

        @Test func `a migrator agrees with its own lock`() async throws {
            let migrator = Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" INTEGER)", "b": "CREATE TABLE \"b\" (\"id\" INTEGER)"])
            let lock = try await Laws.lock(of: migrator)
            #expect(lock.split(separator: "\n").map { String($0.prefix { $0 != " " }) } == ["a", "b"])
            #expect(try await Laws.violations(of: migrator, locked: lock) == [])
        }

        @Test func `a locked migration that renders other statements is a violation`() async throws {
            let lock = try await Laws.lock(of: Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" INTEGER)"]))
            let changed = Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" TEXT)"])
            #expect(try await Laws.violations(of: changed, locked: lock).map(\.law) == ["a migration does not change once it is locked"])
        }

        @Test func `a migration that is not locked yet is a violation that gives the line to add`() async throws {
            let lock = try await Laws.lock(of: Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" INTEGER)"]))
            let grown = Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" INTEGER)", "b": "CREATE TABLE \"b\" (\"id\" INTEGER)"])
            let violations = try await Laws.violations(of: grown, locked: lock)
            #expect(violations.map(\.law) == ["every migration is locked"])
            #expect(violations.first?.expected.hasPrefix("b ") == true)
        }
    }
}

extension `Migrator Tests` {
    @Suite struct `Migrating several schemas` {
        @Test func `each migrator runs in the order given, with its own table`() async throws {
            let database = SQL.Recording()
            let migrators = ["_a_migrations", "_b_migrations"].map { table in
                SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.Identifier(table))
            }
            try await SQL.Migrator<SQL.Recording>.migrate(all: migrators, on: database)
            let created = database.executed.map(\.sql).filter { $0.hasPrefix("CREATE TABLE IF NOT EXISTS") }
            #expect(created.count == 2)
            #expect(created.first?.contains(#""_a_migrations""#) == true)
            #expect(created.last?.contains(#""_b_migrations""#) == true)
        }

        @Test func `a failing migrator stops the ones after it`() async {
            let database = SQL.Recording()
            let failing = SQL.Migrator<SQL.Recording>(
                [SQL.Migration(name: "v1") { _ throws(ISO.`9075`.Error) in throw .execution("boom") }],
                table: ISO.`9075`.Identifier("_a_migrations")
            )
            let after = SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.Identifier("_b_migrations"))
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.migration(name: "v1", .execution("boom"))) {
                try await SQL.Migrator<SQL.Recording>.migrate(all: [failing, after], on: database)
            }
            #expect(database.executed.contains { $0.sql.contains("_b_migrations") } == false)
        }

        @Test func `on a connection, every migrator runs inside the one transaction`() async throws {
            let database = SQL.Recording()
            let migrators = ["_a_migrations", "_b_migrations"].map { table in
                SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.Identifier(table))
            }
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.Error) in
                try SQL.Migrator<SQL.Recording>.migrate(all: migrators, in: connection)
            }
            #expect(database.scopes == [.write])
            #expect(database.executed.map(\.sql).filter { $0.hasPrefix("CREATE TABLE IF NOT EXISTS") }.count == 2)
        }
    }
}
