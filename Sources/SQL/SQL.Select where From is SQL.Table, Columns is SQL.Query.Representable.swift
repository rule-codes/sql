extension SQL.Select where From: SQL.Table, Columns: SQL.Query.Representable {
    public func sectioned<Key: SQL.Query.Representable, each J: SQL.Table>(
        by sectioning: SQL.Sectioning<Key>
    ) -> SQL.Select<(Columns, Key), From, (repeat each J)> where Joins == (repeat each J) {
        let order: SQL.Select<(), From, ()> = From.unscoped.select().order { _ in SQL.Expression(sectioning.order) }
        let name: SQL.Select<Key, From, ()> = From.unscoped.select().select { _ in SQL.Expression(sectioning.select, as: Key.self) }
        let statement: SQL.Select<Columns, From, (repeat each J)> = self
        let ordered: SQL.Select<Columns, From, (repeat each J)> = order + statement
        return ordered + name
    }
}
