extension SQL.Query.Select where QueryValue == (), Joins == () {
    public func sectioned<Key: SQL.Query.Representable>(
        by sectioning: SQL.Sectioning<Key>
    ) -> SQL.Select<(From, Key), From, ()> {
        let columns: SQL.Select<(From, Key), From, ()> = From.unscoped
            .select { ($0, SQL.Expression(sectioning.select, as: Key.self)) }
            .order { _ in SQL.Expression(sectioning.order) }
        return columns + select()
    }
}
