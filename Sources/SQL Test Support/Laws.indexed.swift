public import ISO_9075_3
public import SQL

extension Laws {
    public static func indexed(
        of database: some ISO.`9075`.`3`.Database,
        engine: SQL.Search.Engine
    ) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        try await database.withRollback { connection throws(ISO.`9075`.`3`.Error) in
            let index = SQL.Search.Index("sql_search_index_laws")
            try engine.create(index, on: connection)
            try index.store(Self.catalogued, on: connection)
            return try Self.indexed(on: connection, engine: engine, index: index)
        }
    }

    static let catalogued: [SQL.Search.Document] = [
        .init(key: 1, title: "json", text: "a codec", priority: 1),
        .init(key: 2, title: "codec", text: "reads json", priority: 100),
        .init(key: 3, title: "security-policy", text: "how to report"),
        .init(key: 4, title: "authentication", text: "the security of a token"),
        .init(key: 5, title: "vault", text: "Security, first."),
        .init(key: 6, title: "ecma-262", text: "a language"),
        .init(key: 7, title: "script", text: "after ecma 262", priority: 100),
        .init(key: 8, title: "ietf-rfc-3339", text: "timestamps"),
        .init(key: 9, title: "ietf-rfc-3986", text: "identifiers"),
        .init(key: 10, title: "clock", text: "reads rfc-3339", priority: 100),
        .init(key: 11, title: "mailer", text: "sends the mail"),
        .init(key: 12, title: "relay", text: "send mail on"),
        .init(key: 13, title: "outbox", text: "send later", priority: 100),
        .init(key: 14, title: "inbox", text: "mail received", priority: 100),
        .init(key: 15, title: "stripes", text: "a zebra crossing"),
        .init(key: 16, title: "postgresql", text: "a database"),
        .init(key: 17, title: "queue", text: "first in"),
        .init(key: 18, title: "queue-worker", text: "takes work", priority: 1),
        .init(key: 19, title: "job-queue", text: "holds work", priority: 2),
        .init(key: 20, title: "broker", secondary: "Queue", text: "passes work", priority: 3),
        .init(key: 21, title: "worker", text: "reads a queue", priority: 4),
        .init(key: 22, title: "bravo", text: "lantern", priority: 1),
        .init(key: 23, title: "charlie", text: "lantern", priority: 2),
        .init(key: 24, title: "alpha", text: "lantern", priority: 2),
    ]

    static func indexed(
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        engine: SQL.Search.Engine,
        index: SQL.Search.Index
    ) throws(ISO.`9075`.`3`.Error) -> [Violation] {
        var violations: [Violation] = []
        func expect<Value: Equatable>(_ law: String, _ expected: Value, _ actual: Value) {
            if expected != actual { violations.append(Violation(law: law, expected: "\(expected)", actual: "\(actual)")) }
        }
        func answer(_ typed: String) throws(ISO.`9075`.`3`.Error) -> SQL.Search.Answer {
            guard let words = SQL.Search.Words(typed) else { preconditionFailure("\(typed) asks for something") }
            return try engine.answer(words, in: index, on: connection)
        }
        func every(_ typed: String) throws(ISO.`9075`.`3`.Error) -> [SQL.Search.Key] {
            guard case .every(let hits) = try answer(typed) else { return [] }
            return hits.map(\.key)
        }

        expect("the start of a title gives it first", 1, try every("jso").first)
        for typed in ["secur", "securi", "securit", "security"] {
            expect("\(typed) gives every document with security", [3, 4, 5], try every(typed).sorted())
        }
        expect("a part of a title gives it first", 6, try every("262").first)
        expect("parts of a title give it first", 8, try every("rfc-3339").first)
        expect("every word in any form, and only those documents", [11, 12], try every("send mail").sorted())

        let rare = try answer("send zebra")
        if case .some(let hits) = rare {
            expect("the rarest word counts for most", 15, hits.first?.key)
            expect("documents with some of the words match", [11, 12, 13, 15], hits.map(\.key).sorted())
        } else {
            expect("words no document holds together match some documents", "some", "\(rare)")
        }

        let whole = try answer("securi token")
        if case .some(let hits) = whole {
            expect("only the last word matches by its start", [4], hits.map(\.key))
        } else {
            expect("only the last word matches by its start", "some", "\(whole)")
        }

        expect(
            "no document holds the word, so the nearest title is offered",
            .nearest([SQL.Search.Hit(key: 16, title: "postgresql")]),
            try answer("postgress")
        )
        expect("nothing near is nothing", .nearest([]), try answer("qqqq"))
        expect("title, start of title, word of title, second field, text", [17, 18, 19, 20, 21], try every("queue"))
        expect("equal results go by priority, then by title", [24, 23, 22], try every("lantern"))

        try index.store([.init(key: 15, title: "stripes", text: "a lynx crossing")], on: connection)
        expect("a document stored again replaces what it held", .nearest([]), try answer("zebra"))
        expect("a document stored again is found", [15], try every("lynx"))
        try index.remove(keys: [15], on: connection)
        expect("a removed document is gone", .nearest([]), try answer("lynx"))
        return violations
    }
}
