extension SQL.Sectioning {
    @resultBuilder
    public enum Builder {}
}

extension SQL.Sectioning.Builder {
    public static func buildExpression(_ expression: some SQL.Query.Expression<Key>) -> SQL.Sectioning<Key> where Key: _Orderable {
        SQL.Sectioning(expression)
    }

    public static func buildExpression(_ orderingTerm: _OrderingTerm<Key>) -> SQL.Sectioning<Key> {
        SQL.Sectioning(orderingTerm)
    }

    public static func buildBlock(_ component: SQL.Sectioning<Key>) -> SQL.Sectioning<Key> {
        component
    }

    public static func buildEither(first component: SQL.Sectioning<Key>) -> SQL.Sectioning<Key> {
        component
    }

    public static func buildEither(second component: SQL.Sectioning<Key>) -> SQL.Sectioning<Key> {
        component
    }
}
