public import ISO_9075_Foundation

extension SQL.Columns {
    @dynamicMemberLookup
    public struct Nullable<Root: SQL.Table, Values: SQL.Table>: _TableColumnExpression
    where Values.QueryOutput: SQL.Table {
        package let base: SQL.Columns.Group<Root, Values?>

        package init(base: SQL.Columns.Group<Root, Values?>) {
            self.base = base
        }
    }
}

extension SQL.Columns.Nullable {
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
            Values.QueryOutput.TableColumns, SQL.Columns.Stored<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Stored<Root, Member?> {
        let column = Values.QueryOutput.columns[keyPath: keyPath]
        return SQL.Columns.Stored<Root, Member?>(
            column.name,
            keyPath: base.keyPath.appending(path: \.[member: \Member.self, column: column.keyPath])
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.Columns.Group<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Nullable<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath]
        return SQL.Columns.Nullable<Root, Member>(
            base: SQL.Columns.Group<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[member: \Member.self, column: column.keyPath]
                )
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.Columns.Nullable<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Nullable<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath]
        return SQL.Columns.Nullable<Root, Member>(
            base: SQL.Columns.Group<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        )
    }
}

extension Optional where Wrapped: SQL.Table {
    subscript<Member: SQL.Query.Representable>(
        flattenedMember _: KeyPath<Member, Member>,
        column keyPath: KeyPath<Wrapped, Member.QueryOutput?>
    ) -> Member.QueryOutput? {
        self?[keyPath: keyPath]
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Nullable")
    public typealias OptionalColumnGroup<Root: SQL.Table, Values: SQL.Table> = SQL.Columns.Nullable<Root, Values> where Values.QueryOutput: SQL.Table
}

extension SQL.Columns.Nullable {
    public func `is`<V>(
        _ keyPath: KeyPath<Values.QueryOutput.TableColumns, SQL.Columns.Case<Values.QueryOutput, V>>
    ) -> some SQL.Query.Expression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }

    public func `is`<V>(
        _ keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.Columns.Variant<Values.QueryOutput, V>
        >
    ) -> some SQL.Query.Expression<Bool> {
        self[dynamicMember: keyPath].isNot(nil)
    }
}
