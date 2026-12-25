public import ISO_9075_2

extension SQL.Query {
    @resultBuilder
    public enum Builder<Clause> {
        public static func buildBlock(_ component: [ISO.`9075`.`2`.Fragment]) -> [ISO.`9075`.`2`.Fragment] {
            component
        }

        public static func buildEither(first component: [ISO.`9075`.`2`.Fragment]) -> [ISO.`9075`.`2`.Fragment] {
            component
        }

        public static func buildEither(second component: [ISO.`9075`.`2`.Fragment]) -> [ISO.`9075`.`2`.Fragment] {
            component
        }

        public static func buildOptional(_ component: [ISO.`9075`.`2`.Fragment]?) -> [ISO.`9075`.`2`.Fragment] {
            component ?? []
        }
    }
}

extension SQL.Query.Builder<Bool> {
    public static func buildArray(_ components: [[ISO.`9075`.`2`.Fragment]]) -> [ISO.`9075`.`2`.Fragment] {
        components.map { $0.joined(separator: " AND ") }
    }

    public static func buildExpression(
        _ expression: some SQL.Query.Expression<Bool>
    ) -> [ISO.`9075`.`2`.Fragment] {
        [expression.fragment]
    }

    public static func buildExpression(
        _ expression: some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> [ISO.`9075`.`2`.Fragment] {
        [expression.fragment]
    }

    public static func buildExpression(_ expression: Never?) -> [ISO.`9075`.`2`.Fragment] {
        []
    }
}

extension SQL.Query.Builder<Int> {
    public static func buildExpression(
        _ expression: some SQL.Query.Expression<Int>
    ) -> [ISO.`9075`.`2`.Fragment] {
        [expression.fragment]
    }

    public static func buildExpression(_ expression: Never?) -> [ISO.`9075`.`2`.Fragment] {
        []
    }
}

extension SQL.Query.Builder<()> {
    public static func buildExpression<each C: SQL.Query.Expression>(
        _ expression: (repeat each C)
    ) -> [ISO.`9075`.`2`.Fragment] {
        .fragments(repeat each expression)
    }
}

extension SQL.Query.Builder<_OrderClause> {
    public static func buildExpression<each C: SQL.Query.Expression>(
        _ expression: (repeat each C)
    ) -> [ISO.`9075`.`2`.Fragment] where repeat (each C).QueryValue: _Orderable {
        var orderings: [ISO.`9075`.`2`.Fragment] = []
        for term in repeat each expression {
            orderings.append(contentsOf: term.orderings)
        }
        return orderings
    }

    #if hasFeature(Embedded)
        public static func buildExpression(
            _ expression: some SQL.Query.Expression<()>
        ) -> [ISO.`9075`.`2`.Fragment] {
            [expression.fragment]
        }
    #endif
}

extension SQL.Query.Builder<_StatementClause> {
    public static func buildExpression(
        _ expression: some SQL.Statement
    ) -> [ISO.`9075`.`2`.Fragment] {
        [expression.query]
    }

    public static func buildBlock(
        _ first: [ISO.`9075`.`2`.Fragment],
        _ rest: [ISO.`9075`.`2`.Fragment]...
    ) -> [ISO.`9075`.`2`.Fragment] {
        first + rest.flatMap(\.self)
    }
}
