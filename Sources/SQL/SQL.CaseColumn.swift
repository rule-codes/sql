public import ISO_9075_Foundation

extension SQL {
    public struct CaseColumn<Root: SQL.Table, Payload: SQL.QueryRepresentable & SQL.QueryBindable>:
        SQL.WritableTableColumnExpression
    {
        package let base: SQL.TableColumn<Root, Payload?>

        package init(base: SQL.TableColumn<Root, Payload?>) {
            self.base = base
        }
    }
}

extension SQL.CaseColumn {
    public typealias QueryValue = Payload?

    public typealias Value = Payload?

    public var name: String { base.name }

    public var defaultValue: Payload.QueryOutput?? { base.defaultValue }

    public var keyPath: KeyPath<Root, Payload.QueryOutput?> { base.keyPath }

    public var queryFragment: ISO.`9075`.Fragment { base.queryFragment }

    public var _columns: [SQL.Column<Root>] { base._columns }

    public var _writableColumns: [SQL.Column<Root>] { base._writableColumns }
}

extension SQL {
    @dynamicMemberLookup
    public struct CaseColumnGroup<Root: SQL.Table, Payload: SQL.Table>: _TableColumnExpression
    where Payload.QueryOutput: SQL.Table {
        package let base: SQL.ColumnGroup<Root, Payload?>

        package init(base: SQL.ColumnGroup<Root, Payload?>) {
            self.base = base
        }
    }
}

extension SQL.CaseColumnGroup {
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
            Payload.QueryOutput.TableColumns, SQL.TableColumn<Payload.QueryOutput, Member>
        >
    ) -> SQL.TableColumn<Root, Member?> {
        let column = Payload.QueryOutput.columns[keyPath: keyPath]
        return SQL.TableColumn<Root, Member?>(
            column.name,
            keyPath: base.keyPath.appending(
                path: \.[member: \Member.self, column: column.keyPath]
            )
        )
    }
}

extension SQL.OptionalColumnGroup {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.CaseColumn<Values.QueryOutput, Member>
        >
    ) -> SQL.CaseColumn<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath].base
        return SQL.CaseColumn(
            base: SQL.TableColumn<Root, Member?>(
                column.name,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.CaseColumnGroup<Values.QueryOutput, Member>
        >
    ) -> SQL.CaseColumnGroup<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath].base
        return SQL.CaseColumnGroup(
            base: SQL.ColumnGroup<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        )
    }
}

extension SQL.CaseColumnGroup {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.QueryOutput.TableColumns, SQL.OptionalColumnGroup<Payload.QueryOutput, Member>
        >
    ) -> SQL.OptionalColumnGroup<Root, Member> {
        let column = Payload.QueryOutput.columns[keyPath: keyPath]
        return SQL.OptionalColumnGroup(
            base: SQL.ColumnGroup<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        )
    }
}

public enum _CaseColumn<Root: SQL.Table, Value> {
}

extension _CaseColumn {
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput?>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.CaseColumn<Root, Value>
    where Value: SQL.QueryRepresentable & SQL.QueryBindable {
        SQL.CaseColumn(base: SQL.TableColumn(name, keyPath: keyPath(), default: defaultValue()))
    }

    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput?>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.CaseColumnGroup<Root, Value>
    where Value: SQL.QueryRepresentable, Value: SQL.Table, Value.QueryOutput: SQL.Table {
        SQL.CaseColumnGroup(base: SQL.ColumnGroup(name, keyPath: keyPath(), default: defaultValue()))
    }
}

extension SQL.ColumnGroup {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.CaseColumn<Values.QueryOutput, Member>
        >
    ) -> SQL.CaseColumn<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.CaseColumn(
            base: SQL.TableColumn<Root, Member?>(
                column.name,
                keyPath: self.keyPath.appending(path: column.keyPath)
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.CaseColumnGroup<Values.QueryOutput, Member>
        >
    ) -> SQL.CaseColumnGroup<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.CaseColumnGroup(
            base: SQL.ColumnGroup<Root, Member?>(
                column.groupName,
                keyPath: self.keyPath.appending(path: column.keyPath)
            )
        )
    }
}

extension SQL.Updates {
    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.CaseColumn<Base, Payload>>
    ) -> any SQL.QueryExpression<Payload?> {
        Base.columns[keyPath: keyPath]
    }

    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.CaseColumn<Base, Payload>>
    ) -> any SQL.QueryExpression<Payload> {
        get { SQL.Expression(Base.columns[keyPath: keyPath].queryFragment) }
        set {
            let column = Base.columns[keyPath: keyPath]
            updates.append((column.name, newValue.queryFragment))
            for other in Base.TableColumns.allColumns where other.name != column.name {
                updates.append((other.name, "NULL"))
            }
        }
    }

    @_disfavoredOverload
    @available(
        *,
        unavailable,
        message: """
            Use '#bind' to explicitly wrap this value in a query expression: '$0.column = #bind(value)'
            """
    )
    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.CaseColumn<Base, Payload>>
    ) -> Payload.QueryOutput {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }

    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.CaseColumnGroup<Base, Payload>>
    ) -> any SQL.QueryExpression<Payload> {
        get { SQL.Expression(Base.columns[keyPath: keyPath].queryFragment) }
        set {
            let group = Base.columns[keyPath: keyPath]
            let writableNames = Set(group._writableColumns.map(\.name))
            for (column, value) in zip(group._columns, newValue._allFragments)
            where writableNames.contains(column.name) {
                updates.append((column.name, value))
            }
            for other in Base.TableColumns.allColumns where !group._names.contains(other.name) {
                updates.append((other.name, "NULL"))
            }
        }
    }

    @_disfavoredOverload
    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.CaseColumnGroup<Base, Payload>>
    ) -> _CaseGroupUpdate<Payload> {
        get { _CaseGroupUpdate() }
        set {}
    }
}

@dynamicMemberLookup
public struct _CaseGroupUpdate<Payload: SQL.Table> where Payload.QueryOutput: SQL.Table {}

extension _CaseGroupUpdate {
    @available(
        *,
        unavailable,
        message: "Assign the entire case, instead: '$0.enum = .case(value)'"
    )
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.TableColumns, SQL.TableColumn<Payload.QueryOutput, Member>
        >
    ) -> any SQL.QueryExpression<Member> {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }

    @available(
        *,
        unavailable,
        message: "Assign the entire case, instead: '$0.enum = .case(value)'"
    )
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Payload.TableColumns, SQL.ColumnGroup<Payload.QueryOutput, Member>
        >
    ) -> _CaseGroupUpdate<Member> {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }
}

extension SQL.UpdatesGroup {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.CaseColumn<Values.QueryOutput, Member>
        >
    ) -> any SQL.QueryExpression<Member?> {
        group[dynamicMember: keyPath]
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.CaseColumn<Values.QueryOutput, Member>
        >
    ) -> any SQL.QueryExpression<Member> {
        get { SQL.Expression(group[dynamicMember: keyPath].queryFragment) }
        set {
            let column = group[dynamicMember: keyPath]
            updates.append((column.name, newValue.queryFragment))
            for other in Values.QueryOutput.TableColumns.allColumns
            where other.name != column.name {
                updates.append((other.name, "NULL"))
            }
        }
    }

    @_disfavoredOverload
    @available(
        *,
        unavailable,
        message: """
            Use '#bind' to explicitly wrap this value in a query expression: '$0.column = #bind(value)'
            """
    )
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.CaseColumn<Values.QueryOutput, Member>
        >
    ) -> Member.QueryOutput {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.CaseColumnGroup<Values.QueryOutput, Member>
        >
    ) -> any SQL.QueryExpression<Member> {
        get { SQL.Expression(group[dynamicMember: keyPath].queryFragment) }
        set {
            let caseGroup = group[dynamicMember: keyPath]
            let writableNames = Set(caseGroup._writableColumns.map(\.name))
            for (column, value) in zip(caseGroup._columns, newValue._allFragments)
            where writableNames.contains(column.name) {
                updates.append((column.name, value))
            }
            for other in Values.QueryOutput.TableColumns.allColumns
            where !caseGroup._names.contains(other.name) {
                updates.append((other.name, "NULL"))
            }
        }
    }

    @_disfavoredOverload
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.CaseColumnGroup<Values.QueryOutput, Member>
        >
    ) -> _CaseGroupUpdate<Member> {
        get { _CaseGroupUpdate() }
        set {}
    }
}

extension SQL.TableAlias.TableColumns {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.CaseColumn<Base, Member>>
    ) -> SQL.CaseColumn<SQL.TableAlias<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.CaseColumn(
            base: SQL.TableColumn(
                column.name,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.CaseColumnGroup<Base, Member>>
    ) -> SQL.CaseColumnGroup<SQL.TableAlias<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.CaseColumnGroup(
            base: SQL.ColumnGroup(
                column.groupName,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        )
    }
}
