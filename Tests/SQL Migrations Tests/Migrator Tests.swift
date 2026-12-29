import Byte
import IETF_RFC_9562
import ISO_9075_3
import SQL
import SQL_Migrations
import SQL_Test_Support
import Testing
import Time

enum `Migrator Tests` {}

extension `Migrator Tests` {
    @Suite struct `Registering migrations` {
        @Test func `migrations keep their registration order`() {
            var migrator = SQL.Migrator<SQL.Recording>()
            migrator.register("v1") { _ in }
            migrator.register(SQL.Migration(name: "v2") { _ in })
            #expect(migrator.names == ["v1", "v2"])
        }

        @Test(.timeLimit(.minutes(1))) func `a migration of statements runs them in order and is then recorded`() async throws {
            let database = SQL.Recording()
            var migrator = SQL.Migrator<SQL.Recording>()
            migrator.register("v1", statements: [SQL.Expression("CREATE TABLE a"), SQL.Expression("CREATE TABLE b")])
            try await migrator.migrate(database)
            let executed = database.executed.dropFirst(2)
            #expect(executed.prefix(2).map(\.sql) == ["CREATE TABLE a", "CREATE TABLE b"])
            #expect(executed.dropFirst(2).map(\.values) == [[.text("v1")]])
        }

        @Test func `pending leaves out the applied ones, in order`() {
            let migrator = SQL.Migrator<SQL.Recording>(["a", "b", "c", "d"].map { name in SQL.Migration(name: name) { _ in } })
            #expect(migrator.pending(applied: ["a", "c"]).map(\.name) == ["b", "d"])
        }
    }
}

extension `Migrator Tests` {
    @Suite(.timeLimit(.minutes(1))) struct `Migrating a database` {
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
            database.script([SQL.Row(["name": .text("v1")])])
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
            try await SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.`2`.Identifier("_identity_migrations")).migrate(database)
            #expect(database.executed.first?.sql.hasPrefix(#"CREATE TABLE IF NOT EXISTS "_identity_migrations""#) == true)
            #expect(database.executed.dropFirst().first?.sql == #"SELECT "name" FROM "_identity_migrations""#)
            #expect(database.executed.last?.sql.hasPrefix(#"INSERT INTO "_identity_migrations""#) == true)
        }

        @Test func `a database that cannot keep the bookkeeping is a database error, and no migration runs`() async {
            let database = SQL.Recording()
            database.fail(.connection("lost"))
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.database(.connection("lost"))) {
                try await SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }]).migrate(database)
            }
            #expect(database.executed.isEmpty)
        }

        @Test func `a recorded name that is no text is a decoding error`() async {
            let database = SQL.Recording()
            database.script([])
            database.script([SQL.Row(["name": .int(1)])])
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.self) {
                try await SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }]).migrate(database)
            }
            #expect(database.executed.count == 2)
        }

        @Test func `a failing migration names itself and is not recorded`() async {
            let database = SQL.Recording()
            let migrator = SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ throws(ISO.`9075`.`3`.Error) in throw .execution("boom") }])
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.migration(name: "v1", .execution("boom"))) {
                try await migrator.migrate(database)
            }
            #expect(database.executed.count == 2)
        }
    }
}

extension `Migrator Tests` {
    @Suite(.timeLimit(.minutes(1))) struct `Migrating on a connection` {
        @Test func `one transaction holds the bookkeeping table and every pending migration`() async throws {
            let database = SQL.Recording()
            database.script([])
            database.script([SQL.Row(["name": .text("v1")])])
            let migrator = SQL.Migrator<SQL.Recording>(["v1", "v2", "v3"].map { name in SQL.Migration(name: name) { _ in } })
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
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
                SQL.Migration(name: "v1") { _ throws(ISO.`9075`.`3`.Error) in throw .execution("boom") },
                SQL.Migration(name: "v2") { _ in },
            ])
            await #expect(throws: (any Swift.Error).self) {
                try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
                    try migrator.migrate(in: connection)
                }
            }
            #expect(database.executed.count == 2)
        }
    }
}

extension `Migrator Tests` {
    @Suite(.timeLimit(.minutes(1))) struct `Reading the bookkeeping` {
        @Test func `applied reads every recorded name`() async throws {
            let database = SQL.Recording()
            database.script([SQL.Row(["name": .text("v1")]), SQL.Row(["name": .text("v2")])])
            let applied = try await database.read { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
                try SQL.Migrator<SQL.Recording>().applied(in: connection)
            }
            #expect(applied == ["v1", "v2"])
            #expect(database.executed.first?.sql == #"SELECT "name" FROM "_sql_migrations""#)
        }

        @Test func `record inserts the name in the caller's transaction`() async throws {
            let database = SQL.Recording()
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
                try SQL.Migrator<SQL.Recording>().record("v3", in: connection)
            }
            #expect(database.executed.map(\.values) == [[.text("v3")]])
            #expect(database.executed.first?.sql.hasPrefix(#"INSERT INTO "_sql_migrations""#) == true)
        }
    }
}

extension `Migrator Tests` {
    @Suite(.timeLimit(.minutes(1))) struct `Locking migrations` {
        static func migrator(_ statements: [String: ISO.`9075`.`2`.Fragment]) -> SQL.Migrator<SQL.Recording> {
            SQL.Migrator<SQL.Recording>(
                statements.keys.sorted().map { name in
                    let statement = statements[name] ?? ""
                    return SQL.Migration(name: name) { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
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

        @Test func `a lock checked out with Windows line endings agrees`() async throws {
            let migrator = Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" INTEGER)", "b": "CREATE TABLE \"b\" (\"id\" INTEGER)"])
            let lock = try await Laws.lock(of: migrator).split(separator: "\n").joined(separator: "\r\n") + "\r\n"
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

        static func binding(_ values: [ISO.`9075`.`2`.Value]) -> SQL.Migrator<SQL.Recording> {
            SQL.Migrator<SQL.Recording>([
                SQL.Migration(name: "a") { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
                    _ = try connection.execute(ISO.`9075`.`2`.Rendering(sql: #"INSERT INTO "a" VALUES (?)"#, values: values))
                }
            ])
        }

        static let everyCase: [ISO.`9075`.`2`.Value] = [
            .null,
            .bool(true),
            .int(-42),
            .double(1.5),
            .text("hé"),
            .blob([Byte(bitPattern: 0x00), Byte(bitPattern: 0xff)]),
            .timestamp(Time.Instant(_unchecked: (), secondsSinceUnixEpoch: 1_792_108_800, nanosecondFraction: 123_000_000)),
            .uuid(IETF.RFC.`9562`.UUID(bytes: (0x01, 0x23, 0x45, 0x67, 0x89, 0xab, 0xcd, 0xef, 0x01, 0x23, 0x45, 0x67, 0x89, 0xab, 0xcd, 0xef))),
            .decimal("3.14"),
            .json([Byte(bitPattern: 0x7b), Byte(bitPattern: 0x7d)]),
            .array([.int(1), .array([.text("x")], of: .text)], of: .int),
            .invalid(ISO.`9075`.`2`.Value.Failure("bad")),
        ]

        @Test func `a lock writes each value in this package's own form, whatever its module is named`() async throws {
            let statement = ISO.`9075`.`2`.Rendering(sql: #"INSERT INTO "a" VALUES (?)"#, values: Self.everyCase)
            #expect(
                Laws.Lock.text(of: statement) == #"""
                    INSERT INTO "a" VALUES (?)
                    [null, bool true, int -42, double 4609434218613702656, text 3:hé, blob 00ff, timestamp 1792108800 s 123000000 ns, \#
                    uuid 0123456789abcdef0123456789abcdef, decimal 4:3.14, json 7b7d, array int [int 1, array text [text 1:x]], invalid 3:bad]
                    """#
            )
            #expect(
                try await Laws.lock(of: Self.binding(Self.everyCase))
                    == "a 379d76b3d7bf3492922f9ca268790b6125cc58869c71f566b625ddcf3b403ba4\n"
            )
        }

        @Test func `a lock names the kind of an array's values`() {
            let kinds: [(ISO.`9075`.`2`.Value.Kind, String)] = [
                (.bool, "bool"), (.int, "int"), (.double, "double"), (.text, "text"), (.blob, "blob"), (.timestamp, "timestamp"),
                (.uuid, "uuid"), (.decimal, "decimal"), (.json, "json"),
            ]
            for (kind, name) in kinds {
                #expect(Laws.Lock.text(of: .array([.bool(false)], of: kind)) == "array \(name) [bool false]")
            }
        }

        @Test func `a locked migration that no longer runs is a violation`() async throws {
            let lock = try await Laws.lock(of: Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" INTEGER)", "b": "CREATE TABLE \"b\" (\"id\" INTEGER)"]))
            let shrunk = Self.migrator(["a": "CREATE TABLE \"a\" (\"id\" INTEGER)"])
            #expect(try await Laws.violations(of: shrunk, locked: lock).map(\.law) == ["every locked migration still runs"])
        }

        @Test func `migrations that bind different values have different locks`() async throws {
            let one = try await Laws.lock(of: Self.binding([.text("a")]))
            let other = try await Laws.lock(of: Self.binding([.text("b")]))
            #expect(one != other)
            #expect(try await Laws.lock(of: Self.binding([.int(1)])) != Laws.lock(of: Self.binding([.text("1")])))
        }
    }
}

extension `Migrator Tests` {
    @Suite(.timeLimit(.minutes(1))) struct `Migrating several schemas` {
        @Test func `each migrator runs in the order given, with its own table`() async throws {
            let database = SQL.Recording()
            let migrators = ["_a_migrations", "_b_migrations"].map { table in
                SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.`2`.Identifier(table))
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
                [SQL.Migration(name: "v1") { _ throws(ISO.`9075`.`3`.Error) in throw .execution("boom") }],
                table: ISO.`9075`.`2`.Identifier("_a_migrations")
            )
            let after = SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.`2`.Identifier("_b_migrations"))
            await #expect(throws: SQL.Migrator<SQL.Recording>.Error.migration(name: "v1", .execution("boom"))) {
                try await SQL.Migrator<SQL.Recording>.migrate(all: [failing, after], on: database)
            }
            #expect(database.executed.contains { $0.sql.contains("_b_migrations") } == false)
        }

        @Test func `on a connection, every migrator runs inside the one transaction`() async throws {
            let database = SQL.Recording()
            let migrators = ["_a_migrations", "_b_migrations"].map { table in
                SQL.Migrator<SQL.Recording>([SQL.Migration(name: "v1") { _ in }], table: ISO.`9075`.`2`.Identifier(table))
            }
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
                try SQL.Migrator<SQL.Recording>.migrate(all: migrators, in: connection)
            }
            #expect(database.scopes == [.write])
            #expect(database.executed.map(\.sql).filter { $0.hasPrefix("CREATE TABLE IF NOT EXISTS") }.count == 2)
        }
    }
}
