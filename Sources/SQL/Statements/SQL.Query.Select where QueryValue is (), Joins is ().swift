public import ISO_9075_2

extension SQL.Query.Select where QueryValue == (), Joins == () {
    public func newest(
        @SQL.Query.Builder<()> per partition: (From.Definition) -> [ISO.`9075`.`2`.Fragment],
        @SQL.Query.Builder<()> by order: (From.Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> SQL.SelectOf<From> {
        let window = SQL.Window.Specification(
            partitions: partition(From.columns),
            orderings: order(From.columns).map { "\($0) DESC NULLS LAST" },
            frame: nil
        )
        var inner = select()
        inner.clauses.columns =
            $_isSelecting.withValue(true) { [From._fromTable?.columns()].compactMap(\.self) }
            + ["\(SQL.Window.rowNumber().over { _ in window }) AS \(quote: rank)"]
        let name = From.primary.correlation ?? From.primary.name
        var outer = SQL.SelectOf<From>(clauses: _SelectClauses())
        outer.clauses.from =
            From.primary.correlation == nil ? "(\(inner.query)) AS \(quote: name)" : "(\(inner.query))"
        outer.clauses.where = ["\(quote: name).\(quote: rank) = 1"]
        return outer
    }
}

private let rank = "_newest"
