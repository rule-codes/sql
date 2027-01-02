public import SQL

extension Laws {
    public static func expression<Expression: SQL.Query.Expression>(_ expression: Expression) -> [Violation] {
        let collector = Collector()
        let fragments = expression._allFragments
        collector.expect("an expression has a fragment for each column it is wide", Cardinal(UInt(fragments.count)), Expression._columnWidth)
        collector.expect("an expression is written as its fragments, in their order", text(expression.fragment), text(fragments.joined(separator: ", ")))
        return collector.violations
    }

    public static func collation<Collation: SQL.Collation>(_ collation: Collation) -> [Violation] {
        let collector = Collector()
        let written = text(collation.fragment)
        collector.expect("a collation has a name", collation.name.isEmpty, false)
        collector.expect(
            "a collation is written as its name",
            written == collation.name || written == ISO.`9075`.`2`.Identifier(collation.name).delimited,
            true
        )
        return collector.violations
    }

    static func text(_ fragment: ISO.`9075`.`2`.Fragment) -> String { fragment.debugDescription }
}
