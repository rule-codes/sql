public import ISO_9075_Foundation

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

extension QueryFragmentBuilder<Bool> {
    public static func buildArray(_ components: [[ISO.`9075`.Fragment]]) -> [ISO.`9075`.Fragment] {
        components.map { $0.joined(separator: " AND ") }
    }

    public static func buildExpression(
        _ expression: some QueryExpression<Bool>
    ) -> [ISO.`9075`.Fragment] {
        [expression.queryFragment]
    }

    public static func buildExpression(
        _ expression: some QueryExpression<some _OptionalPromotable<Bool?>>
    ) -> [ISO.`9075`.Fragment] {
        [expression.queryFragment]
    }

    public static func buildExpression(_ expression: Never?) -> [ISO.`9075`.Fragment] {
        []
    }
}

extension QueryFragmentBuilder<Int> {
    public static func buildExpression(
        _ expression: some QueryExpression<Int>
    ) -> [ISO.`9075`.Fragment] {
        [expression.queryFragment]
    }

    public static func buildExpression(_ expression: Never?) -> [ISO.`9075`.Fragment] {
        []
    }
}

extension QueryFragmentBuilder<()> {
    public static func buildExpression<each C: QueryExpression>(
        _ expression: (repeat each C)
    ) -> [ISO.`9075`.Fragment] {
        Array(repeat each expression)
    }
}

extension QueryFragmentBuilder<_StatementClause> {
    public static func buildExpression(
        _ expression: some Statement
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
