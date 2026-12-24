import ISO_9075_2

extension SQL.Columns {
    public protocol Expression<Root, Value>: _TableColumnExpression
    where Value: SQL.Query.Bindable {
        var name: String { get }
    }
}
