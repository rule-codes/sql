public import ISO_9075_2

extension ISO.`9075`.`2`.Fragment.StringInterpolation {
    public mutating func appendInterpolation<QueryValue: SQL.Query.Bindable>(
        _ output: QueryValue.QueryOutput,
        as representableType: QueryValue.Type
    ) {
        appendInterpolation(QueryValue(output: output))
    }

    public mutating func appendInterpolation(bind expression: some SQL.Query.Expression) {
        appendInterpolation(expression.fragment)
    }

    public mutating func appendInterpolation<QueryValue: SQL.Query.Bindable>(bind value: QueryValue?) {
        appendInterpolation(value?.parameter ?? .null)
    }

    @available(
        *,
        unavailable,
        message: "Interpolating a string binds it as a value. Use '\\(bind:)' to bind it, or '\\(raw:)' to append raw SQL."
    )
    public mutating func appendInterpolation(_ string: String) {
        appendInterpolation(bind: string)
    }

    public mutating func appendInterpolation(_ expression: some SQL.Query.Expression) {
        appendInterpolation(expression.fragment)
    }

    public mutating func appendInterpolation(_ statement: some SQL.Query.Partial) {
        appendInterpolation(statement.query)
    }

    public mutating func appendInterpolation<T: SQL.Table>(_ table: T.Type) {
        let primary = table.primary
        if let schema = primary.schema {
            appendInterpolation(quote: schema)
            appendLiteral(".")
        }
        appendInterpolation(ISO.`9075`.`2`.Identifier(primary.correlation ?? primary.name, key: ObjectIdentifier(T.self)))
    }
}
