import ISO_9075

extension SQL.Keyed {
    public protocol Definition<PrimaryKey>: SQL.Definition
    where QueryValue: SQL.Keyed.Table {
        associatedtype PrimaryKey: SQL.Query.Representable & SQL.Query.Expression
        where PrimaryKey.QueryValue == PrimaryKey

        associatedtype PrimaryColumn: _TableColumnExpression<QueryValue, PrimaryKey>

        var primaryKey: PrimaryColumn { get }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Keyed.Definition")
    public typealias PrimaryKeyedTableDefinition = SQL.Keyed.Definition
}
