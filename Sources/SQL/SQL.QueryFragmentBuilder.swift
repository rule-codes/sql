public import ISO_9075_Foundation

extension SQL {
    @resultBuilder
    public enum QueryFragmentBuilder<Clause> {
        public static func buildBlock(_ component: [ISO.`9075`.Fragment]) -> [ISO.`9075`.Fragment] {
            component
        }

        public static func buildEither(first component: [ISO.`9075`.Fragment]) -> [ISO.`9075`.Fragment] {
            component
        }

        public static func buildEither(second component: [ISO.`9075`.Fragment]) -> [ISO.`9075`.Fragment] {
            component
        }

        public static func buildOptional(_ component: [ISO.`9075`.Fragment]?) -> [ISO.`9075`.Fragment] {
            component ?? []
        }
    }
}

extension SQL.QueryFragmentBuilder<Bool> {
    public static func buildArray(_ components: [[ISO.`9075`.Fragment]]) -> [ISO.`9075`.Fragment] {
        components.map { $0.joined(separator: " AND ") }
    }

    public static func buildExpression(
        _ expression: some SQL.QueryExpression<Bool>
    ) -> [ISO.`9075`.Fragment] {
        [expression.queryFragment]
    }

    public static func buildExpression(
        _ expression: some SQL.QueryExpression<some _OptionalPromotable<Bool?>>
    ) -> [ISO.`9075`.Fragment] {
        [expression.queryFragment]
    }

    public static func buildExpression(_ expression: Never?) -> [ISO.`9075`.Fragment] {
        []
    }
}

extension SQL.QueryFragmentBuilder<Int> {
    public static func buildExpression(
        _ expression: some SQL.QueryExpression<Int>
    ) -> [ISO.`9075`.Fragment] {
        [expression.queryFragment]
    }

    public static func buildExpression(_ expression: Never?) -> [ISO.`9075`.Fragment] {
        []
    }
}

extension SQL.QueryFragmentBuilder<()> {
    public static func buildExpression<each C: SQL.QueryExpression>(
        _ expression: (repeat each C)
    ) -> [ISO.`9075`.Fragment] {
        Array(repeat each expression)
    }
}

extension SQL.QueryFragmentBuilder<_StatementClause> {
    public static func buildExpression(
        _ expression: some SQL.Statement
    ) -> [ISO.`9075`.Fragment] {
        [expression.query]
    }

    public static func buildBlock(
        _ first: [ISO.`9075`.Fragment],
        _ rest: [ISO.`9075`.Fragment]...
    ) -> [ISO.`9075`.Fragment] {
        first + rest.flatMap(\.self)
    }
}
