public import ISO_9075_2

extension _JoinClause {
    struct Operator {
        let fragment: ISO.`9075`.`2`.Fragment
    }
}

extension _JoinClause.Operator {
    static let full = Self(fragment: "FULL")

    static let inner = Self(fragment: "INNER")

    static let left = Self(fragment: "LEFT")

    static let right = Self(fragment: "RIGHT")
}
