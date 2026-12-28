import Cardinal
public import ISO_9075_3
public import SQL

extension Laws {
    public static func prompt(
        of database: some ISO.`9075`.`3`.Database,
        engine: SQL.Search.Engine,
        plan: Plan,
        after changes: [ISO.`9075`.`2`.Fragment] = [],
        documents: [SQL.Search.Document]? = nil,
        asking: [String] = ["bakemi", "value77 value154", "ba", "bakemmi"]
    ) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let documents = documents ?? Self.many(8_000)
        return try await database.withRollback { connection throws(ISO.`9075`.`3`.Error) in
            let index = SQL.Search.Index("sql_search_prompt_laws")
            try engine.create(index, on: connection)
            try index.store(documents, on: connection)
            for change in changes + ["ANALYZE"] + plan.preparing {
                _ = try connection.execute(change)
            }
            var violations: [Violation] = []
            for typed in asking {
                guard let words = SQL.Search.Words(typed) else { preconditionFailure("\(typed) asks for something") }
                let statements = [
                    engine.matches(words.words, in: index, limit: 20), engine.neighbours(words.words, in: index, limit: 20),
                ]
                for statement in statements {
                    for scan in try plan.scans(of: statement, in: index, on: connection) {
                        violations.append(
                            Violation(
                                law: "\(typed) is answered through the indexes among \(documents.count) documents",
                                expected: "no scan of a table that grows",
                                actual: scan
                            )
                        )
                    }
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
                key: SQL.Search.Key(rawValue: key),
                title: "\(part(400))\(part(20))\(part(1))",
                secondary: "Module\(key % 97)",
                text: (1...12).map { "value\((key * $0) % 1_009)" }.joined(separator: " "),
                priority: Cardinal(Swift.UInt(key % 13))
            )
        }
    }
}
