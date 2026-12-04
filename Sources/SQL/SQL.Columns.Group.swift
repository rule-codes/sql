public import ISO_9075_Foundation

extension SQL.Columns {
    @dynamicMemberLookup
    public struct Group<Root: SQL.Table, Values: SQL.Table>: _TableColumnExpression
    where Values.QueryOutput: SQL.Table {
        public let groupName: String

        private let _defaultValue: () -> Values.QueryOutput?

        private let _keyPath: () -> KeyPath<Root, Values.QueryOutput>

        public init(
            _ name: String,
            keyPath: @autoclosure @escaping () -> KeyPath<Root, Values.QueryOutput>,
            default defaultValue: @autoclosure @escaping () -> Values.QueryOutput? = nil
        ) {
            self.groupName = name
            self._defaultValue = defaultValue
            self._keyPath = keyPath
        }
    }
}

extension SQL.Columns.Group {
    public typealias Value = Values

    public var _names: [String] { Values.TableColumns.allColumns.map(\.name) }

    public typealias QueryValue = Values

    public var defaultValue: Values.QueryOutput? { _defaultValue() }

    public var keyPath: KeyPath<Root, Values.QueryOutput> { _keyPath() }

    public var queryFragment: ISO.`9075`.Fragment {
        _columns.map(\.queryFragment).joined(separator: ", ")
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.Columns.Stored<Values.QueryOutput, Member>>
    ) -> SQL.Columns.Stored<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.Columns.Stored<Root, Member>(
            column.name,
            keyPath: self.keyPath.appending(path: column.keyPath),
            default: column.defaultValue
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Generated<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Generated<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.Columns.Generated<Root, Member>(
            column.name,
            keyPath: self.keyPath.appending(path: column.keyPath),
            default: column.defaultValue
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.Columns.Group<Values.QueryOutput, Member>>
    ) -> SQL.Columns.Group<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.Columns.Group<Root, Member>(
            column.groupName,
            keyPath: self.keyPath.appending(path: column.keyPath),
            default: column.defaultValue
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Nullable<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Nullable<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.Columns.Nullable(
            base: SQL.Columns.Group<Root, Member?>(
                column.groupName,
                keyPath: self.keyPath.appending(path: column.keyPath)
            )
        )
    }

    public var _columns: [SQL.Column<Root>] {
        Values.QueryOutput.TableColumns.allColumns.map { $0.rooted(at: keyPath) }
    }

    public var _writableColumns: [SQL.Column<Root>] {
        Values.QueryOutput.TableColumns.writableColumns.map { $0.rooted(at: keyPath) }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Group")
    public typealias ColumnGroup<Root: SQL.Table, Values: SQL.Table> = SQL.Columns.Group<Root, Values> where Values.QueryOutput: SQL.Table
}
