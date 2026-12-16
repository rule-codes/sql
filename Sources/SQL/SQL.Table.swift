import Cardinal
public import ISO_9075

extension SQL {
    @dynamicMemberLookup
    public protocol Table: SQL.Query.Representable, SQL.Query.Partial, _SelectSource {
        associatedtype QueryValue = Self

        associatedtype From = Never

        associatedtype Draft = Never

        associatedtype TableColumns: SQL.Definition<Self>

        associatedtype Selection: SQL.Selection<Self>

        associatedtype DefaultScope: SQL.Query.Select<(), Self, ()>

        static var columns: TableColumns { get }

        // swift-linter:disable:next compound identifier
        // REASON: a table's static members share its dynamic member lookup with the column names; the `table` and `schema` words keep `Table.name`, `Table.alias` and `Table.fragment` free for columns of those names.
        static var tableName: String { get }

        // swift-linter:disable:next compound identifier
        // REASON: a table's static members share its dynamic member lookup with the column names; the `table` and `schema` words keep `Table.name`, `Table.alias` and `Table.fragment` free for columns of those names.
        static var tableAlias: String? { get }

        // swift-linter:disable:next compound identifier
        // REASON: a table's static members share its dynamic member lookup with the column names; the `table` and `schema` words keep `Table.name`, `Table.alias` and `Table.fragment` free for columns of those names.
        static var schemaName: String? { get }

        // swift-linter:disable:next compound identifier
        // REASON: a table's static members share its dynamic member lookup with the column names; the `table` and `schema` words keep `Table.name`, `Table.alias` and `Table.fragment` free for columns of those names.
        static var tableFragment: ISO.`9075`.Fragment { get }

        static var all: DefaultScope { get }
    }
}

extension SQL.Table {
    public static var unscoped: SQL.Where<Self> {
        SQL.Where(scope: .unscoped)
    }

    @_disfavoredOverload
    public static var none: SQL.Where<Self> {
        SQL.Where(scope: .empty)
    }

    public static var tableAlias: String? {
        nil
    }

    public static var schemaName: String? {
        nil
    }

    public static var tableFragment: ISO.`9075`.Fragment {
        ISO.`9075`.Fragment(quote: tableName)
    }

    static var _allColumnsFragment: ISO.`9075`.Fragment {
        columns.queryFragment
    }

    public static subscript<Member: _TableColumnExpression>(
        dynamicMember keyPath: KeyPath<TableColumns, Member>
    ) -> Member {
        columns[keyPath: keyPath]
    }

    public var query: ISO.`9075`.Fragment {
        "SELECT \(TableColumns.all.map { "\($0.render(self)) AS \(quote: $0.name)" }.joined(separator: ", "))"
    }

    public var queryFragment: ISO.`9075`.Fragment {
        _allFragments.joined(separator: ", ")
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        TableColumns.all.map { $0.render(self) }
    }
}

extension SQL.Table where DefaultScope == SQL.Where<Self> {
    public static var all: DefaultScope {
        SQL.Where()
    }
}

extension SQL.Table {
    @inlinable
    public static var fetch: SQL.Fetching<DefaultScope> { all.fetch }
}

extension SQL.Table {
    public static func newest(
        @SQL.Query.Builder<()> per partition: (TableColumns) -> [ISO.`9075`.Fragment],
        @SQL.Query.Builder<()> by order: (TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<Self> {
        SQL.Where<Self>().newest(per: partition, by: order)
    }
}
