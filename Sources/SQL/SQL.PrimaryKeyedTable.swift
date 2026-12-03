import ISO_9075_Foundation

extension SQL {
    public protocol PrimaryKeyedTable<PrimaryKey>: SQL.Table
    where
        TableColumns: SQL.PrimaryKeyedTableDefinition<PrimaryKey>,
        Draft: SQL.TableDraft,
        Draft.SourceTable == Self
    {
        associatedtype PrimaryKey: SQL.QueryRepresentable & SQL.QueryExpression
        where PrimaryKey.QueryValue == PrimaryKey
    }
}

extension SQL.TableDraft where SourceTable: SQL.PrimaryKeyedTable {
    public typealias PrimaryKey = SourceTable.PrimaryKey
}

extension SQL.TableDraft {
    public static subscript(
        dynamicMember keyPath: KeyPath<SourceTable.Type, some SQL.Statement<SourceTable>>
    ) -> some SQL.Statement<Self> {
        SQL.SQLQueryExpression("\(project(SourceTable.self, through: keyPath))")
    }

    public static subscript(
        dynamicMember keyPath: KeyPath<SourceTable.Type, some SQL.SelectStatementOf<SourceTable>>
    ) -> SQL.SelectOf<Self> {
        SQL.SelectOf<Self>(clauses: project(SourceTable.self, through: keyPath).asSelect().clauses)
    }

    public static var all: SQL.SelectOf<Self> {
        SQL.SelectOf<Self>(clauses: SourceTable.all.asSelect().clauses)
    }

    public static var schemaName: String? { SourceTable.schemaName }

    public static var tableName: String { SourceTable.tableName }
}

package func project<Root, Value>(
    _ root: Root,
    through keyPath: KeyPath<Root, Value>
) -> Value {
    root[keyPath: keyPath]
}

extension SQL.TableDefinition where QueryValue: SQL.TableDraft {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<QueryValue.SourceTable.TableColumns, Member>
    ) -> Member {
        QueryValue.SourceTable.columns[keyPath: keyPath]
    }
}

extension SQL.PrimaryKeyedTableDefinition where PrimaryColumn: SQL.TableColumnExpression {
    public func count(
        distinct isDistinct: Bool = false,
        filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
    ) -> some SQL.QueryExpression<Int> {
        primaryKey.count(distinct: isDistinct, filter: filter)
    }
}

extension SQL.PrimaryKeyedTable {
    public static func find(
        _ primaryKey: some SQL.QueryExpression<PrimaryKey>
    ) -> SQL.Where<Self> {
        find([primaryKey])
    }

    public static func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<PrimaryKey>>
    ) -> SQL.Where<Self> {
        Self.where { $0.primaryKey.in(primaryKeys) }
    }

    public var primaryKey: PrimaryKey.QueryOutput {
        self[keyPath: Self.columns.primaryKey.keyPath]
    }
}

extension SQL.TableDraft where SourceTable: SQL.PrimaryKeyedTable {
    public static func find(
        _ primaryKey: some SQL.QueryExpression<SourceTable.PrimaryKey>
    ) -> SQL.Where<Self> {
        find([primaryKey])
    }

    public static func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<SourceTable.PrimaryKey>>
    ) -> SQL.Where<Self> {
        Self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Where where From: SQL.PrimaryKeyedTable {
    public func find(_ primaryKey: some SQL.QueryExpression<From.PrimaryKey>) -> Self {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Where where From: SQL.TableDraft, From.SourceTable: SQL.PrimaryKeyedTable {
    public func find(
        _ primaryKey: some SQL.QueryExpression<From.SourceTable.PrimaryKey>
    )
        -> Self
    {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Select where From: SQL.PrimaryKeyedTable {
    public func find(_ primaryKey: some SQL.QueryExpression<From.PrimaryKey>) -> Self {
        and(From.find(primaryKey))
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.PrimaryKey>>
    ) -> Self {
        and(From.find(primaryKeys))
    }
}

extension SQL.Select where From: SQL.TableDraft, From.SourceTable: SQL.PrimaryKeyedTable {
    public func find(
        _ primaryKey: some SQL.QueryExpression<From.SourceTable.PrimaryKey>
    ) -> Self {
        and(From.find(primaryKey))
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        and(From.find(primaryKeys))
    }
}

extension SQL.Update where From: SQL.PrimaryKeyedTable {
    public func find(_ primaryKey: some SQL.QueryExpression<From.PrimaryKey>) -> Self {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Update where From: SQL.TableDraft, From.SourceTable: SQL.PrimaryKeyedTable {
    public func find(
        _ primaryKey: some SQL.QueryExpression<From.SourceTable.PrimaryKey>
    )
        -> Self
    {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Delete where From: SQL.PrimaryKeyedTable {
    public func find(_ primaryKey: some SQL.QueryExpression<From.PrimaryKey>) -> Self {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Delete where From: SQL.TableDraft, From.SourceTable: SQL.PrimaryKeyedTable {
    public func find(
        _ primaryKey: some SQL.QueryExpression<From.SourceTable.PrimaryKey>
    )
        -> Self
    {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.QueryExpression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}
