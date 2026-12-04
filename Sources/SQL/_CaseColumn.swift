import ISO_9075_Foundation

public enum _CaseColumn<Root: SQL.Table, Value> {}

extension _CaseColumn {
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput?>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.Columns.Case<Root, Value>
    where Value: SQL.Query.Representable & SQL.Query.Bindable {
        SQL.Columns.Case(base: SQL.Columns.Stored(name, keyPath: keyPath(), default: defaultValue()))
    }

    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput?>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.Columns.Variant<Root, Value>
    where Value: SQL.Query.Representable, Value: SQL.Table, Value.QueryOutput: SQL.Table {
        SQL.Columns.Variant(base: SQL.Columns.Group(name, keyPath: keyPath(), default: defaultValue()))
    }
}
