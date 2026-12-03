public import ISO_9075_Foundation

extension SQL {
    @dynamicMemberLookup
    public struct OptionalColumnGroup<Root: SQL.Table, Values: SQL.Table>: _TableColumnExpression
    where Values.QueryOutput: SQL.Table {
        package let base: SQL.ColumnGroup<Root, Values?>

        package init(base: SQL.ColumnGroup<Root, Values?>) {
            self.base = base
        }
    }
}

extension SQL.OptionalColumnGroup {
    public typealias QueryValue = Values?

    public typealias Value = Values?

    public var groupName: String { base.groupName }

    public var _names: [String] { base._names }

    public var defaultValue: Values.QueryOutput?? { base.defaultValue }

    public var keyPath: KeyPath<Root, Values.QueryOutput?> { base.keyPath }

    public var queryFragment: ISO.`9075`.Fragment { base.queryFragment }

    public var _columns: [SQL.Column<Root>] { base._columns }

    public var _writableColumns: [SQL.Column<Root>] { base._writableColumns }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.TableColumn<Values.QueryOutput, Member>
        >
    ) -> SQL.TableColumn<Root, Member?> {
        let column = Values.QueryOutput.columns[keyPath: keyPath]
        return SQL.TableColumn<Root, Member?>(
            column.name,
            keyPath: base.keyPath.appending(path: \.[member: \Member.self, column: column.keyPath])
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.ColumnGroup<Values.QueryOutput, Member>
        >
    ) -> SQL.OptionalColumnGroup<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath]
        return SQL.OptionalColumnGroup<Root, Member>(
            base: SQL.ColumnGroup<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[member: \Member.self, column: column.keyPath]
                )
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.OptionalColumnGroup<Values.QueryOutput, Member>
        >
    ) -> SQL.OptionalColumnGroup<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath]
        return SQL.OptionalColumnGroup<Root, Member>(
            base: SQL.ColumnGroup<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        )
    }
}

extension Optional where Wrapped: SQL.Table {
    subscript<Member: SQL.QueryRepresentable>(
        flattenedMember _: KeyPath<Member, Member>,
        column keyPath: KeyPath<Wrapped, Member.QueryOutput?>
    ) -> Member.QueryOutput? {
        self?[keyPath: keyPath] ?? nil
    }
}
