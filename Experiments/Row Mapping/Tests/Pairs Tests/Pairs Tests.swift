import Checks
import Coder
import ISO_9075_Call_Level_Interface
import Pairs
import Row_Mapping_Sample
import SQL
import SQL_Macros
import SQL_Mapping
import SQLite
import SQLite_SQL
import Testing
import Time

@Suite struct `Pairs Tests` {
    typealias Record = Census.Check.Record

    @Test func `a value stored in a database and read back is the same, with a lowercased name`() async throws {
        let check = try Sample.check()
        let row: Record = try Record(check)
        #expect(row.repository == "rule-codes/sql" && row.detail == "the detail" && row.run == "the run")
        let database = try await Sample.database()
        try await database.write { try Record.insert { row }.execute($0) }
        let rows = try await database.read { try Record.where { $0.repository.eq("rule-codes/sql") && $0.kind.eq("linux-release") }.fetch.all($0) }
        let read = try rows.map { row in try Census.Check(row) }
        #expect(read == [try Sample.check("rule-codes/sql")])
        #expect(try await database.read { try Record.where { $0.at.gt(Time.Instant(secondsSinceUnixEpoch: 120)) }.fetch.all($0) }.isEmpty)
    }

    @Test func `an unreadable row can be skipped, or fail the read by its column`() async throws {
        let check = try Sample.check()
        let good: Record = try Record(check)
        let database = try await Sample.database()
        try await database.write { connection in
            try Record.insert { good }.execute(connection)
            try Record.insert { good }.execute(connection)
            try #sql("UPDATE checks SET head = 'no commit' WHERE rowid = 2", as: Void.self).execute(connection)
        }
        let rows = try await database.read { try Record.all.fetch.all($0) }
        #expect(rows.count == 2)
        #expect(rows.compactMap { row in try? Census.Check(row) }.count == 1)
        #expect(throws: SQL.Unreadable(table: "checks", column: "head", stored: "no commit")) { try rows.map { row in try Census.Check(row) } }
    }
}
