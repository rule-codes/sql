public import ISO_9075_Foundation

extension SQL.Columns {
    @dynamicMemberLookup
    public struct Variant<Root: SQL.Table, Payload: SQL.Table>: _TableColumnExpression
    where Payload.QueryOutput: SQL.Table {
        package let base: SQL.Columns.Group<Root, Payload?>

        package init(base: SQL.Columns.Group<Root, Payload?>) {
            self.base = base
        }
    }
}

extension SQL.Columns.Variant {
    public typealias QueryValue = Payload?

    public typealias Value = Payload?

    public var groupName: String { base.groupName }

    public var _names: [String] { base._names }

    public var defaultValue: Payload.QueryOutput?? { base.defaultValue }

    public var keyPath: KeyPath<Root, Payload.QueryOutput?> { base.keyPath }

    public var queryFragment: ISO.`9075`.Fragment { base.queryFragment }

    public var _columns: [SQL.Column<Root>] { base._columns }

    public var _writableColumns: [SQL.Column<Root>] { base._writableColumns }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.QueryOutput.TableColumns, SQL.Columns.Stored<Payload.QueryOutput, Member>
        >
    ) -> SQL.Columns.Stored<Root, Member?> {
        let column = Payload.QueryOutput.columns[keyPath: keyPath]
        return SQL.Columns.Stored<Root, Member?>(
            column.name,
            keyPath: base.keyPath.appending(
                path: \.[member: \Member.self, column: column.keyPath]
            )
        )
    }
}

extension SQL.Columns.Variant {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.QueryOutput.TableColumns, SQL.Columns.Nullable<Payload.QueryOutput, Member>
        >
    ) -> SQL.Columns.Nullable<Root, Member> {
        let column = Payload.QueryOutput.columns[keyPath: keyPath]
        return SQL.Columns.Nullable(
            base: SQL.Columns.Group<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        )
    }
}
