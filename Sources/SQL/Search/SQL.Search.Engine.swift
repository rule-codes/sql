public import Cardinal
public import ISO_9075_2
import Standard_Library_Extensions

extension SQL.Search {
    public struct Engine: Sendable {
        let matching: @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment
        let requiring: @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment
        let ranking: @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment
        let highlighting: @Sendable (Column, Query.Group, Cardinal) -> ISO.`9075`.`2`.Fragment
        let containing: @Sendable (ISO.`9075`.`2`.Fragment, String) -> ISO.`9075`.`2`.Fragment
        let locating: @Sendable (ISO.`9075`.`2`.Fragment, ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment

        public init(
            matching: @escaping @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment,
            requiring: @escaping @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment,
            ranking: @escaping @Sendable (Column, Query.Group) -> ISO.`9075`.`2`.Fragment,
            highlighting: @escaping @Sendable (Column, Query.Group, Cardinal) -> ISO.`9075`.`2`.Fragment,
            containing: @escaping @Sendable (ISO.`9075`.`2`.Fragment, String) -> ISO.`9075`.`2`.Fragment,
            locating: @escaping @Sendable (ISO.`9075`.`2`.Fragment, ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment
        ) {
            self.matching = matching
            self.requiring = requiring
            self.ranking = ranking
            self.highlighting = highlighting
            self.containing = containing
            self.locating = locating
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
        SQL.Expression("(LOWER(\(column.reference)) LIKE LOWER(\(bind: Self.pattern(literal))) ESCAPE '\\')", as: Bool.self)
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

    static func pattern(_ literal: String) -> String {
        let escaped =
            literal
            .replacing("\\", with: "\\\\")
            .replacing("%", with: "\\%")
            .replacing("_", with: "\\_")
        return "%\(escaped)%"
    }
}
