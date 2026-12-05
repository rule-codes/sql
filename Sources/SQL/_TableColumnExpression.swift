import ISO_9075_Foundation

public protocol _TableColumnExpression<Root, Value>: SQL.Query.Expression where Value == QueryValue {
    associatedtype Root: SQL.Table
    associatedtype Value: SQL.Query.Representable

    var _names: [String] { get }

    var defaultValue: Value.QueryOutput? { get }

    var keyPath: KeyPath<Root, Value.QueryOutput> { get }
}
