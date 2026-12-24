public import ISO_9075_2

public struct _LimitClause: SQL.Query.Expression, Sendable {
    let maxLength: ISO.`9075`.`2`.Fragment?
    let offset: ISO.`9075`.`2`.Fragment?
}

extension _LimitClause {
    public typealias QueryValue = Never

    public var fragment: ISO.`9075`.`2`.Fragment {
        var query: ISO.`9075`.`2`.Fragment = "LIMIT \(maxLength ?? "\(ISO.`9075`.`2`.Keyword.unboundedLimit)")"
        if let offset {
            query.append(" OFFSET \(offset)")
        }
        return query
    }

    func aliasing<T: SQL.Table, Name: SQL.Alias>(
        _ table: T.Type,
        as alias: Name.Type
    ) -> Self {
        Self(
            maxLength: maxLength.map { $0.aliasing(table, as: alias) },
            offset: offset.map { $0.aliasing(table, as: alias) }
        )
    }
}
