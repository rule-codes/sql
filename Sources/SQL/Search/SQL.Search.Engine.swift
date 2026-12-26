public import Cardinal
public import ISO_9075_2
public import ISO_9075_3
import Standard_Library_Extensions

extension SQL.Search {
    public struct Engine: Sendable {
        let matching: @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment
        let requiring: @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment
        let ranking: @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment
        let highlighting: @Sendable (Column, Query.Group, Cardinal) -> ISO.`9075`.`2`.Fragment
        let containing: @Sendable (ISO.`9075`.`2`.Fragment, String) -> ISO.`9075`.`2`.Fragment
        let locating: @Sendable (ISO.`9075`.`2`.Fragment, ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment
        let indexing: Indexing

        public init(
            matching: @escaping @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment,
            requiring: @escaping @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment,
            ranking: @escaping @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment,
            highlighting: @escaping @Sendable (Column, Query.Group, Cardinal) -> ISO.`9075`.`2`.Fragment,
            containing: @escaping @Sendable (ISO.`9075`.`2`.Fragment, String) -> ISO.`9075`.`2`.Fragment,
            locating: @escaping @Sendable (ISO.`9075`.`2`.Fragment, ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment,
            indexing: Indexing
        ) {
            self.matching = matching
            self.requiring = requiring
            self.ranking = ranking
            self.highlighting = highlighting
            self.containing = containing
            self.locating = locating
            self.indexing = indexing
        }
    }
}

extension SQL.Search.Engine {
    public func matches(_ column: SQL.Search.Column, _ group: SQL.Search.Query.Group) -> some SQL.Query.Expression<Bool> {
        SQL.Expression(matching(column, group), as: Bool.self)
    }

    public func requires(_ column: SQL.Search.Column, _ group: SQL.Search.Query.Group) -> some SQL.Query.Expression<Bool> {
        SQL.Expression(requiring(column, group), as: Bool.self)
    }

    public func rank(_ column: SQL.Search.Column, _ group: SQL.Search.Query.Group) -> some SQL.Query.Expression<Double> {
        SQL.Expression(ranking(column, group), as: Double.self)
    }

    public func snippet(
        _ column: SQL.Search.Column,
        _ group: SQL.Search.Query.Group,
        words: Cardinal = 32
    ) -> some SQL.Query.Expression<String> {
        SQL.Expression(highlighting(column, group, words), as: String.self)
    }

    public func contains(exactly needle: String, in text: some SQL.Query.Expression<String>) -> some SQL.Query.Expression<Bool> {
        SQL.Expression(containing(text.fragment, needle), as: Bool.self)
    }

    public func position(
        of needle: some SQL.Query.Expression<String>,
        in text: some SQL.Query.Expression<String>
    ) -> some SQL.Query.Expression<Int> {
        SQL.Expression(locating(needle.fragment, text.fragment), as: Int.self)
    }
}

extension SQL.Search.Engine {
    public func holds(_ column: SQL.Search.Column, literal: String) -> some SQL.Query.Expression<Bool> {
        SQL.Expression("(LOWER(\(column.reference)) LIKE LOWER(\(bind: "%\(SQL.Expression<String>.escaped(literal))%")) ESCAPE '\\')", as: Bool.self)
    }

    public func snippet(_ column: SQL.Search.Column, literal: String, context: Cardinal = 100) -> some SQL.Query.Expression<String> {
        let at: ISO.`9075`.`2`.Fragment = locating("LOWER(\(bind: literal))", "LOWER(\(column.reference))")
        let length = Cardinal(UInt(literal.count))
        let open = String(SQL.Search.Snippet.open)
        let close = String(SQL.Search.Snippet.close)
        return SQL.Expression(
            """
            (SUBSTR(\(column.reference), CASE WHEN \(at) - \(raw: context) < 1 THEN 1 ELSE \(at) - \(raw: context) END, \
            \(at) - CASE WHEN \(at) - \(raw: context) < 1 THEN 1 ELSE \(at) - \(raw: context) END) \
            || \(bind: open) || SUBSTR(\(column.reference), \(at), \(raw: length)) || \(bind: close) \
            || SUBSTR(\(column.reference), \(at) + \(raw: length), \(raw: context)))
            """,
            as: String.self
        )
    }
}

extension SQL.Search.Engine {
    public func schema(of index: SQL.Search.Index) -> [ISO.`9075`.`2`.Fragment] {
        let collation = indexing.collation
        var statements: [ISO.`9075`.`2`.Fragment] = [
            """
            CREATE TABLE \(quote: index.name) ("key" \(indexing.key), "title" TEXT NOT NULL, \
            "folded" TEXT \(collation) NOT NULL, "secondary" TEXT NOT NULL, "body" TEXT NOT NULL, \
            "priority" BIGINT NOT NULL\(indexing.columns(index)))
            """,
            """
            CREATE TABLE \(quote: index.words) ("word" TEXT \(collation) NOT NULL, "key" BIGINT NOT NULL, \
            "field" INTEGER NOT NULL, PRIMARY KEY ("word", "key", "field"))
            """,
            "CREATE INDEX \(quote: "\(index.words)_key") ON \(quote: index.words) (\"key\")",
            """
            CREATE TABLE \(quote: index.grams) ("gram" TEXT \(collation) NOT NULL, "term" TEXT \(collation) NOT NULL, \
            "size" INTEGER NOT NULL, PRIMARY KEY ("gram", "term"))
            """,
        ]
        statements += indexing.stems(index)
        return statements
    }

    public func create(
        _ index: SQL.Search.Index,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) {
        for statement in schema(of: index) {
            _ = try connection.execute(statement)
        }
    }
}
