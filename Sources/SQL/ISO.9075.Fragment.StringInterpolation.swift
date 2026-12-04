public import ISO_9075_Foundation

extension ISO.`9075`.Fragment.StringInterpolation {
    public mutating func appendInterpolation<QueryValue: SQL.QueryBindable>(
        _ queryOutput: QueryValue.QueryOutput,
        as representableType: QueryValue.Type
    ) {
        appendInterpolation(QueryValue(queryOutput: queryOutput))
    }

    public mutating func appendInterpolation(bind expression: some SQL.QueryExpression) {
        appendInterpolation(expression.queryFragment)
    }

    public mutating func appendInterpolation(_ expression: some SQL.QueryExpression) {
        appendInterpolation(expression.queryFragment)
    }

    public mutating func appendInterpolation(_ statement: some SQL.PartialSelectStatement) {
        appendInterpolation(statement.query)
    }

    public mutating func appendInterpolation<T: SQL.Table>(_ table: T.Type) {
        if let schemaName = table.schemaName {
            appendInterpolation(quote: schemaName)
            appendLiteral(".")
        }
        appendInterpolation(ISO.`9075`.Identifier(table.tableAlias ?? table.tableName, key: ObjectIdentifier(T.self)))
    }
}
