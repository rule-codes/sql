import ISO_9075_2

extension SQL.Keyed {
    public protocol Definition<PrimaryKey>: SQL.Definition
    where QueryValue: SQL.Keyed.Table {
        associatedtype PrimaryKey: SQL.Query.Representable & SQL.Query.Expression
        where PrimaryKey.QueryValue == PrimaryKey

        associatedtype Primary: _TableColumnExpression<QueryValue, PrimaryKey>

        var primaryKey: Primary { get }
    }
}
