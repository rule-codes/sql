import ISO_9075_2

extension [ISO.`9075`.`2`.Fragment] {
    static func fragments<each Expression: SQL.Query.Expression>(_ expressions: repeat each Expression) -> Self {
        var fragments = Self()
        for expression in repeat each expressions {
            fragments.append(expression.fragment)
        }
        return fragments
    }
}
