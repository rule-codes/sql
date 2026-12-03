import ISO_9075_Foundation

extension SQL {
    public protocol PrimaryKeyedTableDefinition<PrimaryKey>: SQL.TableDefinition
    where QueryValue: SQL.PrimaryKeyedTable {
        associatedtype PrimaryKey: SQL.QueryRepresentable & SQL.QueryExpression
        where PrimaryKey.QueryValue == PrimaryKey

        associatedtype PrimaryColumn: _TableColumnExpression<QueryValue, PrimaryKey>

        var primaryKey: PrimaryColumn { get }
    }
}
