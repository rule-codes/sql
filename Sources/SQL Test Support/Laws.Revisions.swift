public import ISO_9075_Call_Level_Interface
import SQL
import SQL_Revision

extension Laws {
    static let revision = SQL.Revision(table: ISO.`9075`.Identifier("sql_revision_laws_revision"))

    static let counter: ISO.`9075`.Identifier = ISO.`9075`.Identifier("sql_revision_laws_counter")

    struct Increment: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) {
            let value = try Laws.count(counter, in: connection)
            _ = try connection.execute("UPDATE \(counter) SET \(quote: "value") = \(ISO.`9075`.Value.int(Int64(value + 1)))")
        }
    }

    struct Counted: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> Int {
            try Laws.count(counter, in: connection)
        }
    }

    struct Failing: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(Refusal) {
            throw Refusal(statement: nil)
        }
    }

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
            _ = try? await database.execute("DROP TABLE IF EXISTS \(counter)")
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
        func number() async throws(ISO.`9075`.Error) -> Int {
            try await database.read { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) -> Int in try revision.number(in: connection) }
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
        collector.expect("a pinned pass of reads keeps the revision it read first", pin.number, try await number() - 1)
        collector.expect("a pinned pass of reads read the value of its revision", pinned, first)

        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.Error) in
            _ = try connection.execute("DROP TABLE \(counter)")
            _ = try connection.execute("DROP TABLE \(revision.table)")
        }
        return collector.violations
    }
}
