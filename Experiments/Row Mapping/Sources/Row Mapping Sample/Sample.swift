public import Checks
import SQL
import SQL_Macros
public import SQLite
public import SQLite_SQL
import Testing
import Time

public enum Sample {
}

extension Sample {
    public static func check(_ repository: String = "Rule-Codes/SQL") throws -> Census.Check {
        Census.Check(
            repository: .init(repository),
            head: try #require(Git.Commit(rawValue: String(repeating: "a1", count: 20))),
            kind: .linuxRelease,
            state: .red,
            since: .init(secondsSinceUnixEpoch: 60),
            detail: "the detail",
            run: "the run",
            at: .init(secondsSinceUnixEpoch: 120)
        )
    }

    public static func database() async throws -> SQLite.Database {
        let database = try SQLite.Database()
        try await database.write {
            try #sql(
                """
                CREATE TABLE "checks" (
                "repository" TEXT NOT NULL, "head" TEXT NOT NULL, "kind" TEXT NOT NULL, "state" TEXT NOT NULL,
                "since" TIMESTAMP WITH TIME ZONE NOT NULL, "detail" TEXT NOT NULL, "run" TEXT NOT NULL,
                "at" TIMESTAMP WITH TIME ZONE NOT NULL)
                """,
                as: Void.self
            ).execute($0)
        }
        return database
    }
}

extension Sample {
    public static func timing<Row>(_ name: String, write: ([Census.Check]) throws -> [Row], read: ([Row]) throws -> [Census.Check]) throws {
        let count = 100_000
        let kinds = Census.Check.Kind.allCases
        let states = Census.Check.State.allCases
        let checks = (0..<count).compactMap { (index: Int) -> Census.Check? in
            let digits = String(index + 1_000_000, radix: 16)
            guard let head = Git.Commit(rawValue: digits + String(repeating: "a", count: 40 - digits.count)) else { return nil }
            return Census.Check(
                repository: .init("Rule-Codes/Package-\(index % 300)"),
                head: head,
                kind: kinds[index % kinds.count],
                state: states[index % states.count],
                since: .init(secondsSinceUnixEpoch: Int64(index)),
                detail: "detail of check number \(index)",
                run: "https://example.com/runs/\(index)",
                at: .init(secondsSinceUnixEpoch: Int64(index + 60))
            )
        }
        var writes: [Double] = []
        var reads: [Double] = []
        for _ in 0..<11 {
            let clock = ContinuousClock()
            var rows: [Row] = []
            var back: [Census.Check] = []
            try writes.append(clock.measure { rows = try write(checks) } / .nanoseconds(count))
            try reads.append(clock.measure { back = try read(rows) } / .nanoseconds(count))
            precondition(back.count == count && back[7].at == checks[7].at)
        }
        print(name, "write", Int(writes.sorted()[5]), "ns/row, read", Int(reads.sorted()[5]), "ns/row")
    }
}
