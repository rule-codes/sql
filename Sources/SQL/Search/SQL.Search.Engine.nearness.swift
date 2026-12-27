public import Cardinal
package import ISO_9075_2
public import ISO_9075_3

extension SQL.Search.Engine {
    private static var nearness: Int { 300 }

    public func answer(
        _ words: SQL.Search.Words,
        in index: SQL.Search.Index,
        limit: Cardinal = 20,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> SQL.Search.Answer {
        let found: [(hit: SQL.Search.Hit, held: Int)] = try connection.fetchAll(
            matches(words.words, in: index, limit: limit)
        ) { row throws(SQL.Query.Decoding.Error) in
            let key = SQL.Search.Key(rawValue: try Int(decoder: &row))
            let title = try String(decoder: &row)
            return (SQL.Search.Hit(key: key, title: title), try Int(decoder: &row))
        }
        if let first = found.first {
            let hits = found.map(\.hit)
            return first.held == words.words.count ? .every(hits) : .some(hits)
        }
        let nearest = try connection.fetchAll(neighbours(words.words, in: index, limit: limit)) { row throws(SQL.Query.Decoding.Error) in
            let key = SQL.Search.Key(rawValue: try Int(decoder: &row))
            return SQL.Search.Hit(key: key, title: try String(decoder: &row))
        }
        return .nearest(nearest)
    }

    package func matches(_ words: [String], in index: SQL.Search.Index, limit: Cardinal) -> ISO.`9075`.`2`.Fragment {
        var found: [ISO.`9075`.`2`.Fragment] = []
        for (position, word) in words.enumerated() {
            let written: ISO.`9075`.`2`.Fragment =
                position == words.indices.last
                ? "\"word\" >= \(bind: word) AND \"word\" < \(bind: Self.beyond(word))"
                : "\"word\" = \(bind: word)"
            found.append("SELECT \(raw: position), \"key\", \"field\" FROM \(quote: index.words) WHERE \(written)")
            for field in SQL.Search.Field.allCases {
                let stemmed = indexing.stemmed(index, field, word)
                found.append("SELECT \(raw: position), \"key\", \(raw: field.rawValue) FROM (\(stemmed)) AS \"stemmed\"")
            }
        }
        let typed = words.joined(separator: " ")
        return """
            WITH "found" ("word", "key", "field") AS (\(SQL.Search.listed(found, by: " UNION ALL "))), \
            "held" ("word", "key", "field") AS (SELECT "word", "key", MIN("field") FROM "found" GROUP BY "word", "key"), \
            "rarity" ("word", "count") AS (SELECT "word", COUNT(*) FROM "held" GROUP BY "word"), \
            "scored" ("key", "words", "score", "field") AS (SELECT "held"."key", COUNT(*), \
            SUM(1000000000 / "rarity"."count"), MIN("held"."field") FROM "held" \
            JOIN "rarity" ON "rarity"."word" = "held"."word" GROUP BY "held"."key"), \
            "most" ("words") AS (SELECT MAX("words") FROM "scored") \
            SELECT "d"."key", "d"."title", "scored"."words" FROM "scored" \
            JOIN \(quote: index.name) AS "d" ON "d"."key" = "scored"."key" CROSS JOIN "most" \
            WHERE "scored"."words" = \(raw: words.count) OR "most"."words" < \(raw: words.count) \
            ORDER BY "scored"."score" DESC, CASE WHEN "d"."folded" = \(bind: typed) THEN 0 \
            WHEN "d"."folded" >= \(bind: typed) AND "d"."folded" < \(bind: Self.beyond(typed)) THEN 1 \
            WHEN "scored"."field" = \(raw: SQL.Search.Field.title.rawValue) THEN 2 \
            WHEN "scored"."field" = \(raw: SQL.Search.Field.secondary.rawValue) THEN 3 ELSE 4 END, \
            "d"."priority" DESC, "d"."folded", "d"."key" LIMIT \(raw: limit)
            """
    }

    package func neighbours(_ words: [String], in index: SQL.Search.Index, limit: Cardinal) -> ISO.`9075`.`2`.Fragment {
        var near: [ISO.`9075`.`2`.Fragment] = []
        for word in words {
            let grams = SQL.Search.Analysis.grams(word).sorted()
            let listed = SQL.Search.listed(grams.map { "\(bind: $0)" })
            near.append(
                """
                SELECT "term", 1000 * COUNT(*) / (\(raw: grams.count) + "size" - COUNT(*)) \
                FROM \(quote: index.grams) WHERE "gram" IN (\(listed)) GROUP BY "term", "size"
                """
            )
        }
        return """
            WITH "near" ("term", "likeness") AS (\(SQL.Search.listed(near, by: " UNION ALL "))), \
            "close" ("term", "likeness") AS (SELECT "term", "likeness" FROM "near" WHERE "likeness" >= \(raw: Self.nearness)), \
            "best" ("key", "likeness") AS (SELECT "w"."key", MAX("close"."likeness") FROM "close" \
            JOIN \(quote: index.words) AS "w" ON "w"."word" = "close"."term" \
            AND "w"."field" = \(raw: SQL.Search.Field.title.rawValue) GROUP BY "w"."key") \
            SELECT "d"."key", "d"."title" FROM "best" JOIN \(quote: index.name) AS "d" ON "d"."key" = "best"."key" \
            ORDER BY "best"."likeness" DESC, "d"."priority" DESC, "d"."folded", "d"."key" LIMIT \(raw: limit)
            """
    }

    private static func beyond(_ prefix: String) -> String {
        prefix + "\u{10FFFF}"
    }
}
