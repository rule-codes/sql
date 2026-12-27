public import ISO_9075_2
public import ISO_9075_3

extension SQL.Search.Index {
    static var batch: Int { 500 }

    public func store(
        _ documents: [SQL.Search.Document],
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) {
        var latest: [SQL.Search.Key: SQL.Search.Document] = [:]
        for document in documents { latest[document.key] = document }
        let documents = latest.values.sorted { $0.key < $1.key }
        var rows: [ISO.`9075`.`2`.Fragment] = []
        var words: [ISO.`9075`.`2`.Fragment] = []
        var titled: Set<String> = []
        for document in documents {
            let folded = SQL.Search.Analysis.folded(document.title)
            rows.append(
                "(\(raw: document.key), \(bind: document.title), \(bind: folded), \(bind: document.secondary), \(bind: document.text), \(raw: document.priority))"
            )
            let texts: [(SQL.Search.Field, String)] = [
                (.title, document.title), (.secondary, document.secondary), (.text, document.text),
            ]
            for (field, text) in texts {
                for term in SQL.Search.Analysis.terms(text).sorted() {
                    words.append("(\(bind: term), \(raw: document.key), \(raw: field.rawValue))")
                }
            }
            titled.formUnion(SQL.Search.Analysis.terms(document.title))
        }
        var grams: [ISO.`9075`.`2`.Fragment] = []
        for term in titled.sorted() {
            let parts = SQL.Search.Analysis.grams(term)
            for gram in parts.sorted() {
                grams.append("(\(bind: gram), \(bind: term), \(raw: parts.count))")
            }
        }
        try Self.insert(
            "INSERT INTO \(quote: name) (\"key\", \"title\", \"folded\", \"secondary\", \"body\", \"priority\") VALUES ",
            rows,
            """
             ON CONFLICT ("key") DO UPDATE SET "title" = excluded."title", "folded" = excluded."folded", \
            "secondary" = excluded."secondary", "body" = excluded."body", "priority" = excluded."priority"
            """,
            on: connection
        )
        try Self.delete(keys: documents.map(\.key), from: [self.words], on: connection)
        try Self.insert("INSERT INTO \(quote: self.words) (\"word\", \"key\", \"field\") VALUES ", words, on: connection)
        try Self.insert(
            "INSERT INTO \(quote: self.grams) (\"gram\", \"term\", \"size\") VALUES ",
            grams,
            " ON CONFLICT DO NOTHING",
            on: connection
        )
    }

    public func remove(
        keys: [SQL.Search.Key],
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) {
        try Self.delete(keys: keys, from: [name, words], on: connection)
    }

    static func delete(
        keys: [SQL.Search.Key],
        from tables: [String],
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) {
        var rest = keys[...]
        while !rest.isEmpty {
            let listed = SQL.Search.listed(rest.prefix(Self.batch).map { "\(raw: $0)" })
            for table in tables {
                _ = try connection.execute("DELETE FROM \(quote: table) WHERE \"key\" IN (\(listed))")
            }
            rest = rest.dropFirst(Self.batch)
        }
    }

    static func insert(
        _ head: ISO.`9075`.`2`.Fragment,
        _ rows: [ISO.`9075`.`2`.Fragment],
        _ tail: ISO.`9075`.`2`.Fragment = "",
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) {
        var rest = rows[...]
        while !rest.isEmpty {
            _ = try connection.execute("\(head)\(SQL.Search.listed(Array(rest.prefix(Self.batch))))\(tail)")
            rest = rest.dropFirst(Self.batch)
        }
    }
}
