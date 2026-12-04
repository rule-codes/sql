public import ISO_9075_Foundation

struct When: SQL.Query.Expression {
    let predicate: ISO.`9075`.Fragment
    let expression: ISO.`9075`.Fragment
}

extension When {
    typealias QueryValue = Never

    public var queryFragment: ISO.`9075`.Fragment {
        "WHEN \(predicate) THEN \(expression)"
    }
}
