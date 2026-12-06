import Byte
import FIPS_180_4
import IETF_RFC_4122
public import ISO_9075_Call_Level_Interface
public import ISO_9075_Information_Schema
public import SQL
import SQL_Macros
public import SQL_Migrations
import SQL_Revision
import Time

public enum Laws {}

extension Laws {

    static let schema: [ISO.`9075`.Fragment] = [
        #"CREATE TABLE "sql_execution_laws_samples" ("id" INTEGER PRIMARY KEY, "name" TEXT NOT NULL, "ratio" DOUBLE PRECISION NOT NULL, "flag" BOOLEAN NOT NULL, "note" TEXT, "bytes" \#(ISO.9075.Keyword.binaryLargeObject) NOT NULL, "at" TIMESTAMP WITH TIME ZONE NOT NULL, "reference" UUID NOT NULL)"#,
        #"CREATE TABLE "sql_execution_laws_tags" ("id" INTEGER PRIMARY KEY, "sample" INTEGER NOT NULL, "label" TEXT NOT NULL)"#,
        #"CREATE TABLE "sql_execution_laws_texts" ("id" INTEGER PRIMARY KEY, "body" TEXT NOT NULL)"#,
    ]

    static let samples = [
        Sample(id: 1, name: "ada", ratio: 0.5, flag: true, note: nil, bytes: [], at: instant(0), reference: uuid("00000000-0000-4000-8000-000000000001")),
        Sample(
            id: 2,
            name: "grace",
            ratio: 2,
            flag: false,
            note: "compiler",
            bytes: [0x00, 0x7F, 0xFF].map(Byte.init(bitPattern:)),
            at: instant(1_767_225_600),
            reference: uuid("0190b8a4-8a4e-7d2e-9f1c-3b2a1d0e4f5a")
        ),
        Sample(
            id: 3,
            name: "edsger",
            ratio: -1.25,
            flag: true,
            note: "",
            bytes: Array(repeating: Byte(bitPattern: 0x2A), count: 4096),
            at: instant(-86_400),
            reference: uuid("ffffffff-ffff-4fff-bfff-ffffffffffff")
        ),
    ]

    static func instant(_ seconds: Int64) -> Time.Instant {
        Time.Instant(secondsSinceUnixEpoch: seconds)
    }

    static func uuid(_ text: String) -> IETF.RFC.`4122`.UUID {
        do throws(IETF.RFC.`4122`.UUID.Error) {
            return try IETF.RFC.`4122`.UUID(text)
        } catch {
            preconditionFailure("\(text) is a UUID: \(error)")
        }
    }

    static let texts = [
        Text(id: 1, body: "50% off"),
        Text(id: 2, body: "5000 off"),
        Text(id: 3, body: "a_b"),
        Text(id: 4, body: "axb"),
        Text(id: 5, body: "x\\y"),
        Text(id: 6, body: "xy"),
        Text(id: 7, body: "plain"),
        Text(id: 8, body: "%_\\"),
    ]

    static let tags = [
        Tag(id: 1, sample: 1, label: "engine"),
        Tag(id: 2, sample: 2, label: "cobol"),
        Tag(id: 3, sample: 2, label: "navy"),
    ]

    public static func violations(of database: some ISO.`9075`.Database) async throws(ISO.`9075`.Error) -> [Violation] {
        try await database.withRollback { connection throws(ISO.`9075`.Error) in try Self.violations(on: connection) }
            + Self.rollbacks(of: database)
            + Self.revisions(guarding: database)
    }

    static func rollbacks(of database: some ISO.`9075`.Database) async throws(ISO.`9075`.Error) -> [Violation] {
        var violations: [Violation] = []
        func expect<Value: Equatable>(_ law: String, _ actual: Value, _ expected: Value) {
            if actual != expected { violations.append(Violation(law: law, expected: "\(expected)", actual: "\(actual)")) }
        }
        func count() async throws(ISO.`9075`.Error) -> ISO.`9075`.Value? {
            try await database.read { connection throws(ISO.`9075`.Error) in
                try connection.fetchOne(#"SELECT COUNT(*) FROM "sql_execution_laws_rollbacks""#) { row throws(ISO.`9075`.Error) in
                    try row.value(at: 0)
                }
            }
        }
        let insert: ISO.`9075`.Fragment = #"INSERT INTO "sql_execution_laws_rollbacks" ("id") VALUES (1)"#

        _ = try await database.execute(#"CREATE TABLE "sql_execution_laws_rollbacks" ("id" INTEGER PRIMARY KEY)"#)
        do throws(ISO.`9075`.Failure<Refusal>) {
            try await database.write { connection throws(Refusal) in
                do throws(ISO.`9075`.Error) {
                    _ = try connection.execute(insert)
                } catch {
                    throw Refusal(statement: error)
                }
                throw Refusal(statement: nil)
            }
            violations.append(Violation(law: "a write whose body throws its own error fails with it", expected: "the body's error", actual: "a commit"))
        } catch {
            expect("a write whose body throws its own error fails with it", error, .body(Refusal(statement: nil)))
        }
        expect("a write whose body throws its own error rolls back every statement it ran", try await count(), .int(0))

        do throws(ISO.`9075`.Error) {
            try await database.write { connection throws(ISO.`9075`.Error) in
                _ = try connection.execute(insert)
                _ = try connection.execute(#"SELECT "missing" FROM "sql_execution_laws_rollbacks""#)
            }
            violations.append(Violation(law: "a write whose second statement fails fails", expected: "an error", actual: "a commit"))
        } catch {}
        expect("a write whose second statement fails rolls back the first", try await count(), .int(0))
        do throws(Refusal) {
            try await database.write(Inserting(failing: false))
            violations.append(Violation(law: "a transaction whose body throws its own error fails with it", expected: "the body's error", actual: "a commit"))
        } catch {
            expect("a transaction whose body throws its own error fails with it", error, Refusal(statement: nil))
        }
        expect("a transaction whose body throws its own error rolls back", try await count(), .int(0))
        do throws(Refusal) {
            try await database.write(Inserting(failing: true))
            violations.append(Violation(law: "a transaction whose statement fails fails", expected: "an error", actual: "a commit"))
        } catch {
            expect("a transaction whose statement fails comes back as the body's own error, carrying the database's", error.statement != nil, true)
        }
        expect("a transaction whose statement fails rolls back the statements before it", try await count(), .int(0))
        expect("a database that answers is reachable", await database.reachable, true)
        _ = try await database.execute(#"DROP TABLE "sql_execution_laws_rollbacks""#)
        return violations
    }

    static func violations(on connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> [Violation] {
        for statement in schema { _ = try connection.execute(statement) }
        var violations: [Violation] = []
        func expect<Value: Equatable>(_ law: String, _ actual: Value, _ expected: Value) {
            if actual != expected { violations.append(Violation(law: law, expected: "\(expected)", actual: "\(actual)")) }
        }

        try Sample.insert { samples }.execute(connection)
        try Tag.insert { tags }.execute(connection)

        expect("a table counts its rows", try Sample.fetch.count(connection), 3)
        expect("a table fetches every row it holds", try Sample.order(by: \.id).fetch.all(connection), samples)
        expect("a filtered select fetches its one row", try Sample.where { $0.id.eq(2) }.fetch.one(connection), samples[1])
        expect("a select with no row fetches none", try Sample.where { $0.id.eq(9) }.fetch.one(connection), nil)
        expect("a filtered select counts its rows", try Sample.where { $0.flag }.fetch.count(connection), 2)
        expect(
            "a select of columns decodes each column, null included",
            try Sample.order(by: \.id).select { ($0.name, $0.note) }.fetch.all(connection).map { Pair(name: $0, note: $1) },
            samples.map { Pair(name: $0.name, note: $0.note) }
        )
        expect(
            "a select of one column fetches one value",
            try Sample.where { $0.id.eq(3) }.select { $0.ratio }.fetch.one(connection),
            -1.25
        )
        expect(
            "a join fetches each pair of rows",
            try Sample.join(Tag.all) { $0.id.eq($1.sample) }.order { $1.id }.fetch.all(connection).map { Joined(sample: $0.id, tag: $1.label) },
            [Joined(sample: 1, tag: "engine"), Joined(sample: 2, tag: "cobol"), Joined(sample: 2, tag: "navy")]
        )
        expect(
            "an update returns what it changed",
            try Sample.where { $0.id.eq(1) }.update { $0.name = "lovelace" }.returning { $0.name }.fetch.all(connection),
            ["lovelace"]
        )
        expect(
            "a delete returns what it removed",
            try Tag.where { $0.sample.eq(2) }.delete().returning { $0.label }.fetch.all(connection).sorted(),
            ["cobol", "navy"]
        )
        expect("a delete leaves the other rows", try Tag.fetch.count(connection), 1)
        expect("an execute reports the rows it changed", try connection.execute(Sample.where { $0.flag }.update { $0.ratio = 0 }.query), 2)
        expect("an empty table fetches no row", try Tag.where { $0.id.eq(9) }.fetch.all(connection), [])
        expect(
            "a blob, an instant and a UUID come back as they were written",
            try Sample.order(by: \.id).select { ($0.bytes, $0.at, $0.reference) }.fetch.all(connection).map { Typed(bytes: $0, at: $1, reference: $2) },
            samples.map { Typed(bytes: $0.bytes, at: $0.at, reference: $0.reference) }
        )
        try Text.insert { texts }.execute(connection)
        for literal in ["%", "_", "\\", "50%", "a_b", "x\\y", "plain", "%_\\"] {
            expect(
                "a text contains \(literal) as a literal exactly where its characters appear in that order",
                try Text.where { $0.body.contains(literal: literal) }.order(by: \.id).select { $0.id }.fetch.all(connection),
                texts.filter { $0.body.contains(literal) }.map(\.id)
            )
        }
        do throws(ISO.`9075`.Error) {
            try Sample.insert { samples[0] }.execute(connection)
            violations.append(Violation(law: "a duplicate key is refused", expected: "an error", actual: "the row was inserted"))
        } catch {
            expect("a duplicate key is refused as an integrity constraint violation", error.state?.class, ISO.`9075`.Diagnostic.State.integrityConstraintViolation.class)
        }
        return violations
    }

}

extension Laws {
    public static func lock(of migrator: SQL.Migrator<SQL.Recording>) async throws(ISO.`9075`.Error) -> String {
        var lines: [String] = []
        for migration in migrator.migrations {
            let database = SQL.Recording()
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.Error) in
                try migration.up(connection)
            }
            let text = database.executed.map { "\($0.sql)\n\($0.values)" }.joined(separator: "\n")
            lines.append("\(migration.name) \(NIST.FIPS.`180`.`4`.SHA256.digest([Byte](utf8: text)).hex)")
        }
        return lines.joined(separator: "\n") + "\n"
    }

    public static func violations(of migrator: SQL.Migrator<SQL.Recording>, locked: String) async throws(ISO.`9075`.Error) -> [Violation] {
        let collector = Collector()
        let now = try await lock(of: migrator).split(separator: "\n").map(String.init)
        let before = locked.split(separator: "\n").map(String.init)
        for (index, line) in now.enumerated() {
            if index < before.count {
                collector.expect("a migration does not change once it is locked", line, before[index])
            } else {
                collector.record("every migration is locked", expected: line, actual: "no line")
            }
        }
        for line in before.dropFirst(now.count) {
            collector.record("every locked migration still runs", expected: line, actual: "no migration")
        }
        return collector.violations
    }
}

extension Laws {
    public static func violations(of schema: ISO.`9075`.Schema, snapshot: String, ignoring ignored: Set<String> = []) -> [Violation] {
        let collector = Collector()
        let kept = ISO.`9075`.Schema(tables: schema.tables.filter { !ignored.contains($0.name) })
        collector.expect("a fresh database holds the committed schema", kept.description, snapshot)
        return collector.violations
    }
}

extension Laws {
    public static let describing: [ISO.`9075`.Fragment] = [
        #"CREATE TABLE "sql_schema_laws_b" ("id" INTEGER PRIMARY KEY, "name" TEXT NOT NULL, "note" TEXT, "count" BIGINT NOT NULL, "ratio" DOUBLE PRECISION, "flag" BOOLEAN NOT NULL, "bytes" \#(ISO.`9075`.Keyword.binaryLargeObject), "at" TIMESTAMP WITH TIME ZONE NOT NULL, "reference" UUID, "amount" NUMERIC, "document" JSON)"#,
        #"CREATE TABLE "sql_schema_laws_a" ("only" TEXT)"#,
    ]

    public static let described = """
        TABLE "sql_schema_laws_a"
          "only" TEXT
        TABLE "sql_schema_laws_b"
          "id" INT NOT NULL
          "name" TEXT NOT NULL
          "note" TEXT
          "count" INT NOT NULL
          "ratio" DOUBLE
          "flag" BOOL NOT NULL
          "bytes" BLOB
          "at" TIMESTAMP NOT NULL
          "reference" UUID
          "amount" DECIMAL
          "document" JSON

        """
}

extension Laws {
    static let revision = SQL.Revision(table: ISO.`9075`.Identifier("sql_revision_laws_revision"))

    static let counter: ISO.`9075`.Identifier = ISO.`9075`.Identifier("sql_revision_laws_counter")

    static func count(
        _ table: ISO.`9075`.Identifier,
        in connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> Int {
        let values = try connection.fetchAll("SELECT \(quote: "value") FROM \(table)") { row throws(ISO.`9075`.Error) -> Int in
            switch try row.value(at: 0) {
            case .int(let value): Int(value)
            case let value: throw .decoding("a count, not \(value)")
            }
        }
        return values.first ?? -1
    }

    static func revisions<Database: ISO.`9075`.Database>(guarding database: Database) async -> [Violation] {
        do throws(ISO.`9075`.Error) {
            return try await revisions(of: database)
        } catch {
            // swift-linter:disable:next try optional
            // REASON: best-effort cleanup after a failed run; the run's own error is the one reported.
            _ = try? await database.execute("DROP TABLE IF EXISTS \(counter)")
            // swift-linter:disable:next try optional
            // REASON: best-effort cleanup after a failed run; the run's own error is the one reported.
            _ = try? await database.execute("DROP TABLE IF EXISTS \(revision.table)")
            return [Violation(law: "the revision laws run to the end", expected: "no error", actual: "\(error)")]
        }
    }

    static func revisions<Database: ISO.`9075`.Database>(of database: Database) async throws(ISO.`9075`.Error) -> [Violation] {
        let collector = Collector()
        let revision = Self.revision
        let counter = Self.counter
        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) in
            try revision.create(in: connection)
            _ = try connection.execute("CREATE TABLE \(counter) (\(quote: "value") BIGINT NOT NULL)")
            _ = try connection.execute("INSERT INTO \(counter) (\(quote: "value")) VALUES (0)")
        }
        func number() async throws(ISO.`9075`.Error) -> Cardinal {
            try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) -> Cardinal in try revision.number(in: connection) }
        }

        collector.expect("a new revision table is at revision 0", try await number(), 0)
        try await database.write(Increment(), moving: revision)
        collector.expect("a write that moves the revision moves it by one", try await number(), 1)
        try await database.write(Increment(), holding: revision)
        collector.expect("a write that holds the revision leaves it", try await number(), 1)
        do throws(Refusal) {
            try await database.write(Failing(), moving: revision)
            collector.record("a failing write fails", expected: "its error", actual: "a commit")
        } catch {}
        collector.expect("a write that fails leaves the revision where it was", try await number(), 1)

        let writers = 8
        let before = try await database.read(Counted())
        let refused = await withTaskGroup(of: Bool.self) { group in
            for _ in 0..<writers {
                group.addTask {
                    do throws(ISO.`9075`.Error) {
                        try await database.write(Increment(), holding: revision)
                        return false
                    } catch {
                        return true
                    }
                }
            }
            return await group.reduce(0) { $1 ? $0 + 1 : $0 }
        }
        collector.expect("writers that hold the revision all commit", refused, 0)
        collector.expect("writers that hold the revision queue, so none loses another's change", try await database.read(Counted()), before + writers)

        let memo = SQL.Revision.Memo<String>(revision: revision)
        let first = try await memo.value(of: Counted(), for: "counter", in: database)
        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) in
            _ = try connection.execute("UPDATE \(counter) SET \(quote: "value") = \(ISO.`9075`.Value.int(-5))")
        }
        collector.expect("a read at an unmoved revision is answered from the memo", try await memo.value(of: Counted(), for: "counter", in: database), first)
        let pin = SQL.Revision.Pin()
        let pinned = try await memo.value(of: Counted(), for: "counter", in: database, pinned: pin)
        try await database.write(Increment(), moving: revision)
        collector.expect("a read after a write that moved the revision is read again", try await memo.value(of: Counted(), for: "counter", in: database), -4)
        collector.expect("a pinned pass of reads keeps the revision it read first", pin.number.map { $0 + 1 }, try await number())
        collector.expect("a pinned pass of reads read the value of its revision", pinned, first)

        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) in
            _ = try connection.execute("DROP TABLE \(counter)")
            _ = try connection.execute("DROP TABLE \(revision.table)")
        }
        return collector.violations
    }
}
