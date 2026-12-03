import Byte
import FIPS_180_4
public import ISO_9075_Call_Level_Interface
public import SQL
public import SQL_Migrations

extension Laws {
    public static func lock(of migrator: SQL.Migrator<TestDatabase>) async throws(ISO.`9075`.Error) -> String {
        var lines: [String] = []
        for migration in migrator.migrations {
            let database = TestDatabase()
            try await database.write { (connection: borrowing TestDatabase.Connection) throws(ISO.`9075`.Error) in
                try migration.up(connection)
            }
            let text = database.executed.map { "\($0.sql)\n\($0.values)" }.joined(separator: "\n")
            lines.append("\(migration.name) \(NIST.FIPS.`180`.`4`.SHA256.digest([Byte](utf8: text)).hex)")
        }
        return lines.joined(separator: "\n") + "\n"
    }

    public static func violations(of migrator: SQL.Migrator<TestDatabase>, locked: String) async throws(ISO.`9075`.Error) -> [Violation] {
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
