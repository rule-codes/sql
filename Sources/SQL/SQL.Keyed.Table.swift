import ISO_9075_Foundation

extension SQL.Keyed {
    public protocol Table<PrimaryKey>: SQL.Table
    where
        TableColumns: SQL.Keyed.Definition<PrimaryKey>,
        Draft: SQL.Draft,
        Draft.SourceTable == Self
    {
        associatedtype PrimaryKey: SQL.Query.Representable & SQL.Query.Expression
        where PrimaryKey.QueryValue == PrimaryKey
    }
}

extension SQL.Draft where SourceTable: SQL.Keyed.Table {
    public typealias PrimaryKey = SourceTable.PrimaryKey
}

extension SQL.Draft {
    public static subscript(
        dynamicMember keyPath: KeyPath<SourceTable.Type, some SQL.Statement<SourceTable>>
    ) -> some SQL.Statement<Self> {
        SQL.Expression("\(project(SourceTable.self, through: keyPath))")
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

extension SQL.Definition where QueryValue: SQL.Draft {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<QueryValue.SourceTable.TableColumns, Member>
    ) -> Member {
        QueryValue.SourceTable.columns[keyPath: keyPath]
    }
}

extension SQL.Keyed.Definition where PrimaryColumn: SQL.Columns.Expression {
    public func count(
        distinct isDistinct: Bool = false,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<Int> {
        primaryKey.count(distinct: isDistinct, filter: filter)
    }
}

extension SQL.Keyed.Table {
    public static func find(
        _ primaryKey: some SQL.Query.Expression<PrimaryKey>
    ) -> SQL.Where<Self> {
        find([primaryKey])
    }

    public static func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<PrimaryKey>>
    ) -> SQL.Where<Self> {
        Self.where { $0.primaryKey.in(primaryKeys) }
    }

    public var primaryKey: PrimaryKey.QueryOutput {
        self[keyPath: Self.columns.primaryKey.keyPath]
    }
}

extension SQL.Draft where SourceTable: SQL.Keyed.Table {
    public static func find(
        _ primaryKey: some SQL.Query.Expression<SourceTable.PrimaryKey>
    ) -> SQL.Where<Self> {
        find([primaryKey])
    }

    public static func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<SourceTable.PrimaryKey>>
    ) -> SQL.Where<Self> {
        Self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Where where From: SQL.Keyed.Table {
    public func find(_ primaryKey: some SQL.Query.Expression<From.PrimaryKey>) -> Self {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Where where From: SQL.Draft, From.SourceTable: SQL.Keyed.Table {
    public func find(
        _ primaryKey: some SQL.Query.Expression<From.SourceTable.PrimaryKey>
    )
        -> Self
    {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Select where From: SQL.Keyed.Table {
    public func find(_ primaryKey: some SQL.Query.Expression<From.PrimaryKey>) -> Self {
        and(From.find(primaryKey))
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.PrimaryKey>>
    ) -> Self {
        and(From.find(primaryKeys))
    }
}

extension SQL.Select where From: SQL.Draft, From.SourceTable: SQL.Keyed.Table {
    public func find(
        _ primaryKey: some SQL.Query.Expression<From.SourceTable.PrimaryKey>
    ) -> Self {
        and(From.find(primaryKey))
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        and(From.find(primaryKeys))
    }
}

extension SQL.Update where From: SQL.Keyed.Table {
    public func find(_ primaryKey: some SQL.Query.Expression<From.PrimaryKey>) -> Self {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Update where From: SQL.Draft, From.SourceTable: SQL.Keyed.Table {
    public func find(
        _ primaryKey: some SQL.Query.Expression<From.SourceTable.PrimaryKey>
    )
        -> Self
    {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Delete where From: SQL.Keyed.Table {
    public func find(_ primaryKey: some SQL.Query.Expression<From.PrimaryKey>) -> Self {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL.Delete where From: SQL.Draft, From.SourceTable: SQL.Keyed.Table {
    public func find(
        _ primaryKey: some SQL.Query.Expression<From.SourceTable.PrimaryKey>
    )
        -> Self
    {
        find([primaryKey])
    }

    public func find(
        _ primaryKeys: some Swift.Sequence<some SQL.Query.Expression<From.SourceTable.PrimaryKey>>
    ) -> Self {
        self.where { $0.primaryKey.in(primaryKeys) }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Keyed.Table")
    public typealias PrimaryKeyedTable = SQL.Keyed.Table
}
