public import ISO_9075_Foundation

extension SQL {
    public protocol TableColumnExpression<Root, Value>: _TableColumnExpression
    where Value: SQL.QueryBindable {
        var name: String { get }
    }
}
