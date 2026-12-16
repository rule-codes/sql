public import ISO_9075

extension ISO.`9075`.Fragment.StringInterpolation {
    public mutating func appendInterpolation<QueryValue: SQL.Query.Bindable>(
        _ queryOutput: QueryValue.QueryOutput,
        as representableType: QueryValue.Type
    ) {
        appendInterpolation(QueryValue(queryOutput: queryOutput))
    }

    public mutating func appendInterpolation(bind expression: some SQL.Query.Expression) {
        appendInterpolation(expression.queryFragment)
    }

    public mutating func appendInterpolation<QueryValue: SQL.Query.Bindable>(bind value: QueryValue?) {
        appendInterpolation(value?.queryBinding ?? .null)
    }

    @available(
        *,
        deprecated,
        message: "Interpolating a string binds it as a value. Use '\\(bind:)' to bind it, or '\\(raw:)' to append raw SQL."
    )
    public mutating func appendInterpolation(_ string: String) {
        appendInterpolation(bind: string)
    }

    public mutating func appendInterpolation(_ expression: some SQL.Query.Expression) {
        appendInterpolation(expression.queryFragment)
    }

    public mutating func appendInterpolation(_ statement: some SQL.Query.Partial) {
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
