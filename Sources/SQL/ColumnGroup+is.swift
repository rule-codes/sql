extension SQL.ColumnGroup where QueryValue: SQL.Table {
    public func `is`<V>(
        _ keyPath: KeyPath<Values.TableColumns, SQL.CaseColumn<Values.QueryOutput, V>>
    ) -> some SQL.QueryExpression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }

    public func `is`<V>(
        _ keyPath: KeyPath<Values.TableColumns, SQL.CaseColumnGroup<Values.QueryOutput, V>>
    ) -> some SQL.QueryExpression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }
}

extension SQL.OptionalColumnGroup {
    public func `is`<V>(
        _ keyPath: KeyPath<Values.QueryOutput.TableColumns, SQL.CaseColumn<Values.QueryOutput, V>>
    ) -> some SQL.QueryExpression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }

    public func `is`<V>(
        _ keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.CaseColumnGroup<Values.QueryOutput, V>
        >
    ) -> some SQL.QueryExpression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }
}
