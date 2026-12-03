public import ISO_9075_Foundation

extension SQL {
    @dynamicMemberLookup
    public struct ColumnGroup<Root: SQL.Table, Values: SQL.Table>: _TableColumnExpression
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

extension SQL.ColumnGroup {
    public typealias Value = Values

    public var _names: [String] { Values.TableColumns.allColumns.map(\.name) }

    public typealias QueryValue = Values

    public var defaultValue: Values.QueryOutput? { _defaultValue() }

    public var keyPath: KeyPath<Root, Values.QueryOutput> { _keyPath() }

    public var queryFragment: ISO.`9075`.Fragment {
        _columns.map(\.queryFragment).joined(separator: ", ")
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.TableColumn<Values.QueryOutput, Member>>
    ) -> SQL.TableColumn<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.TableColumn<Root, Member>(
            column.name,
            keyPath: self.keyPath.appending(path: column.keyPath),
            default: column.defaultValue
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.GeneratedColumn<Values.QueryOutput, Member>
        >
    ) -> SQL.GeneratedColumn<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.GeneratedColumn<Root, Member>(
            column.name,
            keyPath: self.keyPath.appending(path: column.keyPath),
            default: column.defaultValue
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.ColumnGroup<Values.QueryOutput, Member>>
    ) -> SQL.ColumnGroup<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.ColumnGroup<Root, Member>(
            column.groupName,
            keyPath: self.keyPath.appending(path: column.keyPath),
            default: column.defaultValue
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.OptionalColumnGroup<Values.QueryOutput, Member>
        >
    ) -> SQL.OptionalColumnGroup<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.OptionalColumnGroup(
            base: SQL.ColumnGroup<Root, Member?>(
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
