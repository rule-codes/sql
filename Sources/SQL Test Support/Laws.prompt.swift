public import ISO_9075_3
public import SQL

extension Laws {
    public static func prompt(
        of database: some ISO.`9075`.`3`.Database,
        engine: SQL.Search.Engine,
        documents count: Int = 8_000,
        within bound: Duration = .milliseconds(50)
    ) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        try await database.withRollback { connection throws(ISO.`9075`.`3`.Error) in
            let index = SQL.Search.Index("sql_search_speed_laws")
            try engine.create(index, on: connection)
            try index.store(Self.many(count), on: connection)
            _ = try connection.execute("ANALYZE")
            var violations: [Violation] = []
            for typed in ["bakemi", "value77 value154", "ba", "bakemmi"] {
                guard let words = SQL.Search.Words(typed) else { preconditionFailure("\(typed) asks for something") }
                let clock = ContinuousClock()
                var fastest = Duration.seconds(60)
                for _ in 0..<5 {
                    let start = clock.now
                    _ = try engine.answer(words, in: index, on: connection)
                    fastest = Swift.min(fastest, start.duration(to: clock.now))
                }
                if fastest > bound {
                    violations.append(
                        Violation(law: "\(typed) is answered in time among \(count) documents", expected: "\(bound)", actual: "\(fastest)")
                    )
                }
            }
            return violations
        }
    }

    static let syllables = [
        "ba", "ke", "mi", "no", "pu", "ra", "se", "ti", "vo", "xu",
        "dal", "fen", "gir", "hol", "jum", "lab", "mer", "nil", "por", "sut",
    ]

    static func many(_ count: Int) -> [SQL.Search.Document] {
        (1...count).map { key in
            let part = { (power: Int) in Self.syllables[(key - 1) / power % Self.syllables.count] }
            return SQL.Search.Document(
                key: key,
                title: "\(part(400))\(part(20))\(part(1))",
                secondary: "Module\(key % 97)",
                text: (1...12).map { "value\((key * $0) % 1_009)" }.joined(separator: " "),
                priority: key % 13
            )
        }
    }
}
