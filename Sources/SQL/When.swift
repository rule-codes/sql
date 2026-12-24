public import ISO_9075_2

struct When: SQL.Query.Expression {
    let predicate: ISO.`9075`.`2`.Fragment
    let expression: ISO.`9075`.`2`.Fragment
}

extension When {
    typealias QueryValue = Never

    public var fragment: ISO.`9075`.`2`.Fragment {
        "WHEN \(predicate) THEN \(expression)"
    }
}
