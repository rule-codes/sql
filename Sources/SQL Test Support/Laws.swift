import Byte_Test_Support
import IETF_RFC_9562_Test_Support
public import ISO_9075_11_Test_Support
public import SQL
import SQL_Macros
public import SQL_Migrations
import SQL_Revision
public import Time_Test_Support

public enum Laws {}

extension Laws {

    static let schema: [ISO.`9075`.`2`.Fragment] = [
        #"CREATE TABLE "sql_execution_laws_samples" ("id" INTEGER PRIMARY KEY, "name" TEXT NOT NULL, "ratio" DOUBLE PRECISION NOT NULL, "flag" BOOLEAN NOT NULL, "note" TEXT, "bytes" \#(ISO.`9075`.`2`.Keyword.binaryLargeObject) NOT NULL, "at" TIMESTAMP WITH TIME ZONE NOT NULL, "reference" UUID NOT NULL)"#,
        #"CREATE TABLE "sql_execution_laws_tags" ("id" INTEGER PRIMARY KEY, "sample" INTEGER NOT NULL, "label" TEXT NOT NULL)"#,
        #"CREATE TABLE "sql_execution_laws_texts" ("id" INTEGER PRIMARY KEY, "body" TEXT NOT NULL)"#,
        #"CREATE TABLE "sql_execution_laws_stamps" ("id" INTEGER PRIMARY KEY, "count" BIGINT NOT NULL, "text" TEXT NOT NULL)"#,
    ]

    static let samples = [
        Sample(id: 1, name: "ada", ratio: 0.5, flag: true, note: nil, bytes: [], at: instant(0), reference: IETF.RFC.`9562`.UUID(fixture: "00000000-0000-4000-8000-000000000001")),
        Sample(
            id: 2,
            name: "grace",
            ratio: 2,
            flag: false,
            note: "compiler",
            bytes: [0x00, 0x7F, 0xFF].map(Byte.init(bitPattern:)),
            at: instant(1_767_225_600),
            reference: IETF.RFC.`9562`.UUID(fixture: "0190b8a4-8a4e-7d2e-9f1c-3b2a1d0e4f5a")
        ),
        Sample(
            id: 3,
            name: "edsger",
            ratio: -1.25,
            flag: true,
            note: "",
            bytes: Array(repeating: Byte(bitPattern: 0x2A), count: 4096),
            at: instant(-86_400),
            reference: IETF.RFC.`9562`.UUID(fixture: "ffffffff-ffff-4fff-bfff-ffffffffffff")
        ),
    ]

    public static func instant(_ seconds: Int64) -> Time.Instant {
        Time.Instant(secondsSinceUnixEpoch: seconds)
    }

    static let stamped: [Time.Instant] = [
        instant(0),
        Time.Instant(_unchecked: (), secondsSinceUnixEpoch: 1_792_108_800, nanosecondFraction: 123_000_000),
        Time.Instant(_unchecked: (), secondsSinceUnixEpoch: -2, nanosecondFraction: 500_000_000),
    ]

    static let texts = [
        Text(id: 1, body: "50% off"),
        Text(id: 2, body: "5000 off"),
        Text(id: 3, body: "a_b"),
        Text(id: 4, body: "axb"),
        Text(id: 5, body: "x\\y"),
        Text(id: 6, body: "xy"),
        Text(id: 7, body: "plain"),
        Text(id: 8, body: "%_\\"),
        Text(id: 9, body: "Plain"),
        Text(id: 10, body: "ab"),
        Text(id: 11, body: "a-c"),
        Text(id: 12, body: "é"),
    ]

    static let tags = [
        Tag(id: 1, sample: 1, label: "engine"),
        Tag(id: 2, sample: 2, label: "cobol"),
        Tag(id: 3, sample: 2, label: "navy"),
    ]

    public static func violations(of database: some ISO.`9075`.`3`.Database) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        try await database.withRollback { connection throws(ISO.`9075`.`3`.Error) in try Self.violations(on: connection) }
            + database.withRollback { connection throws(ISO.`9075`.`3`.Error) in try Self.pages(on: connection) }
            + Self.rollbacks(of: database)
            + Self.revisions(guarding: database)
            + Self.holds(guarding: database)
    }

    static func rollbacks(of database: some ISO.`9075`.`3`.Database) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        var violations: [Violation] = []
        func expect<Value: Equatable>(_ law: String, _ actual: Value, _ expected: Value) {
            if actual != expected { violations.append(Violation(law: law, expected: "\(expected)", actual: "\(actual)")) }
        }
        func count() async throws(ISO.`9075`.`3`.Error) -> ISO.`9075`.`2`.Value? {
            try await database.read { connection throws(ISO.`9075`.`3`.Error) in
                try connection.fetchOne(#"SELECT COUNT(*) FROM "sql_execution_laws_rollbacks""#) { row throws(ISO.`9075`.`3`.Error) in
                    try row.value(at: 0)
                }
            }
        }
        let insert: ISO.`9075`.`2`.Fragment = #"INSERT INTO "sql_execution_laws_rollbacks" ("id") VALUES (1)"#

        _ = try await database.execute(#"CREATE TABLE "sql_execution_laws_rollbacks" ("id" INTEGER PRIMARY KEY)"#)
        do throws(ISO.`9075`.`3`.Failure<Refusal>) {
            try await database.write { connection throws(Refusal) in
                do throws(ISO.`9075`.`3`.Error) {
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

        do throws(ISO.`9075`.`3`.Error) {
            try await database.write { connection throws(ISO.`9075`.`3`.Error) in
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

    static func violations(on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) -> [Violation] {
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
            "the newest row of each group is the one whose order column is greatest",
            try Tag.newest(per: { $0.sample }, by: { $0.id }).order(by: \.id).fetch.all(connection),
            [tags[0], tags[2]]
        )
        expect(
            "the rows that go in are narrowed before they are ranked",
            try Tag.where { $0.id < 3 }.newest(per: { $0.sample }, by: { $0.id }).order(by: \.id).fetch.all(connection),
            [tags[0], tags[1]]
        )
        expect(
            "a filter on the newest rows applies after they are ranked",
            try Tag.newest(per: { $0.sample }, by: { $0.id }).where { $0.label.eq("cobol") }.fetch.all(connection),
            []
        )
        expect(
            "the newest rows count as rows",
            try Tag.newest(per: { $0.sample }, by: { $0.id }).fetch.count(connection),
            2
        )
        expect(
            "a window function numbers the rows of each partition",
            try Tag.order(by: \.id).select {
                ($0.id, SQL.Window.rowNumber().over { $0.partition(by: Tag.columns.sample).order(by: Tag.columns.id) })
            }.fetch.all(connection).map { Pair(name: "\($0)", note: "\($1)") },
            [Pair(name: "1", note: "1"), Pair(name: "2", note: "1"), Pair(name: "3", note: "2")]
        )
        let labels = Tag.where { $0.sample.eq(2) }.select { $0.label }.union(.all, Sample.select { $0.name })
        expect("a compound select orders its rows by a result column", try labels.order().fetch.all(connection), ["ada", "cobol", "edsger", "grace", "navy"])
        expect("a compound select gives no more rows than its limit", try labels.order().limit(2).fetch.all(connection), ["ada", "cobol"])
        expect(
            "a compound select within its bound returns every row",
            try labels.order().fetch.all(connection, maximum: 5),
            ["ada", "cobol", "edsger", "grace", "navy"]
        )
        do throws(ISO.`9075`.`3`.Error) {
            let rows = try labels.order().fetch.all(connection, maximum: 3)
            violations.append(Violation(law: "a compound select past its bound is refused", expected: "a cardinality violation", actual: "\(rows.count) rows"))
        } catch {
            expect("a compound select past its bound is refused as a cardinality violation", error.state, .cardinalityViolation)
        }
        expect("a fetch within its bound returns every row", try Tag.order(by: \.id).fetch.all(connection, maximum: 3), tags)
        do throws(ISO.`9075`.`3`.Error) {
            let rows = try Tag.order(by: \.id).fetch.all(connection, maximum: 2)
            violations.append(Violation(law: "a fetch past its bound is refused", expected: "a cardinality violation", actual: "\(rows.count) rows"))
        } catch {
            expect("a fetch past its bound is refused as a cardinality violation", error.state, .cardinalityViolation)
        }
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
        try Stamp.insert { stamped.enumerated().map { Stamp(id: $0.offset + 1, count: $0.element, text: $0.element) } }.execute(connection)
        let stamps = try Stamp.order(by: \.id).fetch.all(connection)
        expect(
            "an instant stored as whole seconds since the Unix epoch comes back at the start of its second",
            stamps.map(\.count),
            stamped.map { instant($0.seconds) }
        )
        expect("an instant stored as timestamp text comes back as it was written", stamps.map(\.text), stamped)
        try Text.insert { texts }.execute(connection)
        expect(
            "a text ordered by its bytes stands where its bytes stand, whatever the language of the database",
            try Text.all.order { $0.body.collate(.bytes) }.select { $0.body }.fetch.all(connection),
            texts.map(\.body).sorted { $0.utf8.lexicographicallyPrecedes($1.utf8) }
        )
        for literal in ["%", "_", "\\", "50%", "a_b", "x\\y", "plain", "%_\\"] {
            expect(
                "a text contains \(literal) as a literal exactly where its characters appear in that order",
                try Text.where { $0.body.contains(literal: literal) }.order(by: \.id).select { $0.id }.fetch.all(connection),
                texts.filter { $0.body.contains(literal) }.map(\.id)
            )
            expect(
                "a text has the prefix \(literal) as a literal exactly where it starts with those characters",
                try Text.where { $0.body.hasPrefix(literal) }.order(by: \.id).select { $0.id }.fetch.all(connection),
                texts.filter { $0.body.hasPrefix(literal) }.map(\.id)
            )
        }
        expect(
            "like matches with case",
            try Text.where { $0.body.like("pla%") }.order(by: \.id).select { $0.id }.fetch.all(connection),
            [7]
        )
        expect(
            "like ignoring case matches either case",
            try Text.where { $0.body.like(ignoringCase: "PLA%") }.order(by: \.id).select { $0.id }.fetch.all(connection),
            [7, 9]
        )
        do throws(ISO.`9075`.`3`.Error) {
            try Sample.insert { samples[0] }.execute(connection)
            violations.append(Violation(law: "a duplicate key is refused", expected: "an error", actual: "the row was inserted"))
        } catch {
            expect("a duplicate key is refused as an integrity constraint violation", error.state?.class, ISO.`9075`.`3`.Diagnostic.State.integrityConstraintViolation.class)
        }
        return violations
    }

}

extension Laws {
    public static func lock(of migrator: SQL.Migrator<SQL.Recording>) async throws(ISO.`9075`.`3`.Error) -> String {
        var lines: [String] = []
        for migration in migrator.migrations {
            let database = SQL.Recording()
            try await database.write { (connection: borrowing SQL.Recording.Connection) throws(ISO.`9075`.`3`.Error) in
                try migration.up(connection)
            }
            let text = database.executed.map(Lock.text(of:)).joined(separator: "\n")
            lines.append(migration.lock(text))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    public static func violations(of migrator: SQL.Migrator<SQL.Recording>, locked: String) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let collector = Collector()
        let now = try await lock(of: migrator).split(separator: "\n").map(String.init)
        let before = locked.split(whereSeparator: \.isNewline).map(String.init)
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
    public static func violations(of schema: ISO.`9075`.`11`.Schema, snapshot: String, ignoring ignored: Set<String> = []) -> [Violation] {
        let collector = Collector()
        let recorded = snapshot.split(separator: "\r\n", omittingEmptySubsequences: false).joined(separator: "\n")
        collector.expect("a fresh database holds the committed schema", schema.ignoring(ignored).description, recorded)
        return collector.violations
    }
}

extension Laws {
    public static let describing: [ISO.`9075`.`2`.Fragment] = [
        #"CREATE TABLE "sql_schema_laws_b" ("id" INTEGER PRIMARY KEY, "name" TEXT NOT NULL, "note" TEXT, "count" BIGINT NOT NULL, "ratio" DOUBLE PRECISION, "flag" BOOLEAN NOT NULL, "bytes" \#(ISO.`9075`.`2`.Keyword.binaryLargeObject), "at" TIMESTAMP WITH TIME ZONE NOT NULL, "reference" UUID, "amount" NUMERIC, "document" JSON)"#,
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
    static let revision = SQL.Revision(table: ISO.`9075`.`2`.Identifier("sql_revision_laws_revision"))

    static let counter: ISO.`9075`.`2`.Identifier = ISO.`9075`.`2`.Identifier("sql_revision_laws_counter")

    static func count(
        _ table: ISO.`9075`.`2`.Identifier,
        in connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> Int {
        let values = try connection.fetchAll("SELECT \(quote: "value") FROM \(table)") { row throws(ISO.`9075`.`3`.Error) -> Int in
            switch try row.value(at: 0) {
            case .int(let value): Int(value)
            case let value: throw .decoding("a count, not \(value)")
            }
        }
        return values.first ?? -1
    }

    static func revisions<Database: ISO.`9075`.`3`.Database>(guarding database: Database) async -> [Violation] {
        do throws(ISO.`9075`.`3`.Error) {
            return try await revisions(of: database)
        } catch {
            do throws(ISO.`9075`.`3`.Error) {
                _ = try await database.execute("DROP TABLE IF EXISTS \(counter)")
            } catch {}
            do throws(ISO.`9075`.`3`.Error) {
                _ = try await database.execute("DROP TABLE IF EXISTS \(revision.table)")
            } catch {}
            return [Violation(law: "the revision laws run to the end", expected: "no error", actual: "\(error)")]
        }
    }

    static func revisions<Database: ISO.`9075`.`3`.Database>(of database: Database) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let collector = Collector()
        let revision = Self.revision
        let counter = Self.counter
        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            try revision.create(in: connection)
            _ = try connection.execute("CREATE TABLE \(counter) (\(quote: "value") BIGINT NOT NULL)")
            _ = try connection.execute("INSERT INTO \(counter) (\(quote: "value")) VALUES (0)")
        }
        func number() async throws(ISO.`9075`.`3`.Error) -> Cardinal {
            try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Cardinal in try revision.number(in: connection) }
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
                    do throws(ISO.`9075`.`3`.Error) {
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
        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            _ = try connection.execute("UPDATE \(counter) SET \(quote: "value") = \(ISO.`9075`.`2`.Value.int(-5))")
        }
        collector.expect("a read at an unmoved revision is answered from the memo", try await memo.value(of: Counted(), for: "counter", in: database), first)
        let pin = SQL.Revision.Pin()
        let pinned = try await memo.value(of: Counted(), for: "counter", in: database, pinned: pin)
        try await database.write(Increment(), moving: revision)
        collector.expect("a read after a write that moved the revision is read again", try await memo.value(of: Counted(), for: "counter", in: database), -4)
        collector.expect("a pinned pass of reads keeps the revision it read first", pin.number.map { $0.add.saturating(.one) }, try await number())
        collector.expect("a pinned pass of reads read the value of its revision", pinned, first)

        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            _ = try connection.execute("DROP TABLE \(counter)")
            _ = try connection.execute("DROP TABLE \(revision.table)")
        }
        return collector.violations
    }
}

extension Laws {
    static func holds<Database: ISO.`9075`.`3`.Database>(guarding database: Database) async -> [Violation] {
        do throws(ISO.`9075`.`3`.Error) {
            return try await holds(of: database)
        } catch {
            do throws(ISO.`9075`.`3`.Error) {
                _ = try await database.execute("DROP TABLE IF EXISTS \(Account.table)")
            } catch {}
            return [Violation(law: "the laws of a held row run to the end", expected: "no error", actual: "\(error)")]
        }
    }

    static func holds<Database: ISO.`9075`.`3`.Database>(of database: Database) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let collector = Collector()
        let accounts = [Account(id: 1, taken: 0), Account(id: 2, taken: 7)]
        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            _ = try connection.execute("CREATE TABLE \(Account.table) (\(quote: "id") INTEGER PRIMARY KEY, \(quote: "taken") BIGINT NOT NULL)")
            try Account.insert { accounts }.execute(connection)
        }
        func written<Value>(
            _ body: sending (borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> sending Value
        ) async throws(ISO.`9075`.`3`.Error) -> sending Value {
            try await database.write(body)
        }
        collector.expect(
            "a cardinal comes back as it was written",
            try await written { connection throws(ISO.`9075`.`3`.Error) in try Account.order(by: \.id).fetch.all(connection) },
            accounts
        )
        collector.expect(
            "a select that holds its rows answers them",
            try await written { connection throws(ISO.`9075`.`3`.Error) in try Account.order(by: \.id).held().fetch.all(connection) },
            accounts
        )
        collector.expect(
            "a select that holds its rows returns every row within its bound",
            try await written { connection throws(ISO.`9075`.`3`.Error) in try Account.order(by: \.id).held().fetch.all(connection, maximum: 2) },
            accounts
        )
        do throws(ISO.`9075`.`3`.Error) {
            let rows = try await written { connection throws(ISO.`9075`.`3`.Error) in try Account.order(by: \.id).held().fetch.all(connection, maximum: 1) }
            collector.expect("a select that holds its rows is bounded as any other", "\(rows.count) rows", "a cardinality violation")
        } catch {
            collector.expect("a select that holds its rows is bounded as any other", error.state, .cardinalityViolation)
        }
        collector.expect(
            "a select that finds no row holds none",
            try await written { connection throws(ISO.`9075`.`3`.Error) in try Account.where { $0.id.eq(9) }.held().fetch.one(connection) },
            nil
        )

        let takers = 2
        let turns = 40
        let refused = await withTaskGroup(of: Int.self) { group in
            for _ in 0..<takers {
                group.addTask {
                    var refused = 0
                    for _ in 0..<turns {
                        do throws(ISO.`9075`.`3`.Error) {
                            try await database.write(Taking(account: 1))
                        } catch {
                            refused += 1
                        }
                    }
                    return refused
                }
            }
            return await group.reduce(0, +)
        }
        collector.expect("takers that hold one row all commit", refused, 0)
        let after = try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> [Account] in
            try Account.order(by: \.id).fetch.all(connection)
        }
        collector.expect(
            "a taker that waited for a held row reads it as the taker before left it, so none loses another's change",
            after,
            [Account(id: 1, taken: Cardinal(UInt(takers * turns))), accounts[1]]
        )

        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            _ = try connection.execute("UPDATE \(Account.table) SET \(quote: "taken") = -1 WHERE \(quote: "id") = 2")
        }
        do throws(ISO.`9075`.`3`.Error) {
            let accounts = try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> [Account] in
                try Account.where { $0.id.eq(2) }.fetch.all(connection)
            }
            collector.record("a negative number is refused as a cardinal", expected: "an error", actual: "\(accounts)")
        } catch {}
        _ = try await database.execute("DROP TABLE \(Account.table)")
        return collector.violations
    }
}

extension Laws {
    public static func violations<Database: ISO.`9075`.`3`.Database>(
        installing migrator: SQL.Migrator<Database>,
        on database: Database,
        schema: (Database) async throws(ISO.`9075`.`3`.Error) -> ISO.`9075`.`11`.Schema
    ) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let collector = Collector()
        guard await collector.attempt("a migrator installs", { () async throws(SQL.Migrator<Database>.Error) in try await migrator.migrate(database) }) != nil else {
            return collector.violations
        }
        let once = try await schema(database).description
        await collector.attempt("a migrator installs twice", { () async throws(SQL.Migrator<Database>.Error) in try await migrator.migrate(database) })
        collector.expect("a migrator installed twice leaves the schema as installed once", try await schema(database).description, once)
        let applied = try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Set<String> in
            try migrator.applied(in: connection)
        }
        collector.expect("an installed migrator has no migration pending", migrator.pending(applied: applied).map(\.name), [])
        return collector.violations
    }
}

extension Laws {
    public static func search(
        of database: some ISO.`9075`.`3`.Database,
        engine: SQL.Search.Engine,
        create: ISO.`9075`.`2`.Fragment
    ) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        try await database.withRollback { connection throws(ISO.`9075`.`3`.Error) in
            _ = try connection.execute(create)
            try Searched.insert { Self.searched.map { Searched.Draft(id: $0.id, body: $0.body) } }.execute(connection)
            return try Self.search(on: connection, engine: engine)
        }
    }

    static let searched = [
        Searched(id: 1, body: "Value types in Swift keep structures fast"),
        Searched(id: 2, body: "A reducer composes; the Store runs effects"),
        Searched(id: 3, body: "We test the reducer with a TestStore"),
        Searched(id: 4, body: "Parsers turn strings into values: @Dependency is code"),
        Searched(id: 5, body: "Store, store, store: the store holds the state of a store"),
    ]

    static func search(
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        engine: SQL.Search.Engine
    ) throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let column = SQL.Search.Column(\Searched.Definition.body)
        var violations: [Violation] = []
        func expect<Value: Equatable>(_ law: String, _ expected: Value, _ actual: Value) {
            if expected != actual { violations.append(Violation(law: law, expected: "\(expected)", actual: "\(actual)")) }
        }
        func query(_ text: String) -> SQL.Search.Query {
            guard let query = SQL.Search.Query(text) else { preconditionFailure("\(text) asks for something") }
            return query
        }
        func ids(_ condition: ISO.`9075`.`2`.Fragment) throws(ISO.`9075`.`3`.Error) -> [Int] {
            try SQL.Expression("SELECT \"id\" FROM \"sql_search_laws\" WHERE \(condition) ORDER BY \"id\"", as: Int.self)
                .fetch.all(connection)
        }
        func matching(_ group: SQL.Search.Query.Group) -> ISO.`9075`.`2`.Fragment {
            engine.matches(column, group).fragment
        }

        let every = query("reducer store")
        let both: [Int] = try SQL.Expression(
            """
            SELECT "id" FROM "sql_search_laws" WHERE \(matching(every.groups[0])) \
            INTERSECT SELECT "id" FROM "sql_search_laws" WHERE \(matching(every.groups[1])) ORDER BY "id"
            """,
            as: Int.self
        )
        .fetch.all(connection)
        expect("every word matches", [2], both)

        expect("either word of an OR group matches", [1, 4], try ids(matching(query("parsers OR structures").groups[0])))
        expect("a stemmed form matches", [2], try ids(matching(query("composing").groups[0])))
        expect("a required group matches as its match does", [2, 3], try ids(engine.requires(column, query("reducer").groups[0]).fragment))

        let excluding = query("reducer -testing")
        if let exclusion = excluding.exclusion {
            let kept: [Int] = try SQL.Expression(
                """
                SELECT "id" FROM "sql_search_laws" WHERE \(matching(excluding.groups[0])) \
                EXCEPT SELECT "id" FROM "sql_search_laws" WHERE \(matching(exclusion)) ORDER BY "id"
                """,
                as: Int.self
            )
            .fetch.all(connection)
            expect("an excluded word removes a row", [2], kept)
        } else {
            expect("a leading minus is an exclusion", "none", "an exclusion")
        }

        let literal = query("\"@dependency\"")
        expect("a literal matches in any case", [4], try ids(engine.holds(column, literal: literal.literals[0]).fragment))

        let reducer = query("reducer").groups[0]
        let snippet: String? = try SQL.Expression(
            "SELECT \(engine.snippet(column, reducer)) FROM \"sql_search_laws\" WHERE \(matching(reducer)) AND \"id\" = 2",
            as: String.self
        )
        .fetch.one(connection)
        expect("a snippet marks the match", ["reducer"], (snippet.map { SQL.Search.Snippet(marked: $0).highlighted } ?? []).map { $0.lowercased() })

        let around: String? = try SQL.Expression(
            "SELECT \(engine.snippet(column, literal: "@DEPENDENCY", context: 6)) FROM \"sql_search_laws\" WHERE \"id\" = 4",
            as: String.self
        )
        .fetch.one(connection)
        expect("a literal snippet marks the literal in the text's case", "lues: ⟪@Dependency⟫ is co", around)

        let store = query("store").groups[0]
        let ranked: [Int] = try SQL.Expression(
            "SELECT \"id\" FROM \"sql_search_laws\" WHERE \(matching(store)) ORDER BY \(engine.rank(column, store)) DESC",
            as: Int.self
        )
        .fetch.all(connection)
        expect("the better match ranks first", [5, 2], ranked)

        let exact: [Int] = try ids(engine.contains(exactly: "Store", in: SQL.Expression(column.reference, as: String.self)).fragment)
        expect("exact containment keeps case", [2, 3, 5], exact)

        let position: Int? = try SQL.Expression(
            "SELECT \(engine.position(of: SQL.Expression("\(bind: "reducer")", as: String.self), in: SQL.Expression(column.reference, as: String.self))) FROM \"sql_search_laws\" WHERE \"id\" = 2",
            as: Int.self
        )
        .fetch.one(connection)
        expect("a position counts from 1", 3, position)
        return violations
    }
}
