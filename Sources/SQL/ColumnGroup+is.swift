extension SQL.Columns.Group where QueryValue: SQL.Table {
    public func `is`<V>(
        _ keyPath: KeyPath<Values.TableColumns, SQL.Columns.Case<Values.QueryOutput, V>>
    ) -> some SQL.Query.Expression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }

    public func `is`<V>(
        _ keyPath: KeyPath<Values.TableColumns, SQL.Columns.Variant<Values.QueryOutput, V>>
    ) -> some SQL.Query.Expression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }
}

extension SQL.Columns.Nullable {
    public func `is`<V>(
        _ keyPath: KeyPath<Values.QueryOutput.TableColumns, SQL.Columns.Case<Values.QueryOutput, V>>
    ) -> some SQL.Query.Expression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }

    public func `is`<V>(
        _ keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.Columns.Variant<Values.QueryOutput, V>
        >
    ) -> some SQL.Query.Expression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }
}
