public import ISO_9075_Foundation

extension SQL {
    @dynamicMemberLookup
    public protocol Table: SQL.QueryRepresentable, SQL.PartialSelectStatement, _SelectSource {
        associatedtype QueryValue = Self

        associatedtype From = Never

        associatedtype Draft = Never

        associatedtype TableColumns: SQL.TableDefinition<Self>

        associatedtype Selection: SQL.TableExpression<Self>

        associatedtype DefaultScope: SQL.SelectStatement<(), Self, ()>

        static var columns: TableColumns { get }

        static var tableName: String { get }

        static var tableAlias: String? { get }

        static var schemaName: String? { get }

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
        "SELECT \(TableColumns.allColumns.map { "\($0.render(self)) AS \(quote: $0.name)" }.joined(separator: ", "))"
    }

    public var queryFragment: ISO.`9075`.Fragment {
        _allFragments.joined(separator: ", ")
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        TableColumns.allColumns.map { $0.render(self) }
    }
}

extension SQL.Table where DefaultScope == SQL.Where<Self> {
    public static var all: DefaultScope {
        SQL.Where()
    }
}
