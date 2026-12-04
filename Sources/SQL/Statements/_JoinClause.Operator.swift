public import ISO_9075_Foundation

extension _JoinClause {
    struct Operator {
        let queryFragment: ISO.`9075`.Fragment
    }
}

extension _JoinClause.Operator {
    static let full = Self(queryFragment: "FULL")

    static let inner = Self(queryFragment: "INNER")

    static let left = Self(queryFragment: "LEFT")

    static let right = Self(queryFragment: "RIGHT")
}
