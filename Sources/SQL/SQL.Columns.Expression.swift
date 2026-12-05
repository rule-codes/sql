import ISO_9075_Foundation

extension SQL.Columns {
    public protocol Expression<Root, Value>: _TableColumnExpression
    where Value: SQL.Query.Bindable {
        var name: String { get }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Expression")
    public typealias TableColumnExpression = SQL.Columns.Expression
}
