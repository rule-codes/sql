import ISO_9075_3
import SQL
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.bug("https://github.com/rule-codes/Issues/issues/348"), .hang)
struct `SQL.Search.Index.batch Tests` {
    @Test func `documents stored together take no longer than the same documents stored one at a time`() async throws {
        let documents = (1...500).map { SQL.Search.Document(key: .init(rawValue: $0), title: "a", secondary: "b", text: "c") }
        let index = SQL.Search.Index("documents")
        let clock = ContinuousClock()
        var together = Duration.seconds(60)
        var apart = Duration.seconds(60)
        for _ in 0..<3 {
            var start = clock.now
            try await SQL.Recording().write { connection throws(ISO.`9075`.`3`.Error) in
                try index.store(documents, on: connection)
            }
            together = Swift.min(together, start.duration(to: clock.now))
            start = clock.now
            try await SQL.Recording().write { connection throws(ISO.`9075`.`3`.Error) in
                for document in documents { try index.store([document], on: connection) }
            }
            apart = Swift.min(apart, start.duration(to: clock.now))
        }
        #expect(together < apart, "together: \(together), one at a time: \(apart)")
    }
}

extension `SQL.Search.Index.batch Tests` {
    @Test func `removing keys deletes them from the documents and from their words`() async throws {
        let recording = SQL.Recording()
        try await recording.write { connection throws(ISO.`9075`.`3`.Error) in
            try SQL.Search.Index("documents").remove(keys: [1, 2], on: connection)
        }
        #expect(
            recording.executed.map(\.sql) == [
                #"DELETE FROM "documents" WHERE "key" IN (1, 2)"#,
                #"DELETE FROM "documents_words" WHERE "key" IN (1, 2)"#,
            ]
        )
    }
}
