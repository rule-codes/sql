import ISO_9075_Foundation

extension SQL.Columns {
    public protocol Writable<Root, Value>: SQL.Columns.Expression {}
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Writable")
    public typealias WritableTableColumnExpression = SQL.Columns.Writable
}
