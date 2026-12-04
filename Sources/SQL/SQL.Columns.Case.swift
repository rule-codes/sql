public import ISO_9075_Foundation

extension SQL.Columns {
    public struct Case<Root: SQL.Table, Payload: SQL.Query.Representable & SQL.Query.Bindable>:
        SQL.Columns.Writable
    {
        package let base: SQL.Columns.Stored<Root, Payload?>

        package init(base: SQL.Columns.Stored<Root, Payload?>) {
            self.base = base
        }
    }
}

extension SQL.Columns.Case {
    public typealias QueryValue = Payload?

    public typealias Value = Payload?

    public var name: String { base.name }

    public var defaultValue: Payload.QueryOutput?? { base.defaultValue }

    public var keyPath: KeyPath<Root, Payload.QueryOutput?> { base.keyPath }

    public var queryFragment: ISO.`9075`.Fragment { base.queryFragment }

    public var _columns: [SQL.Column<Root>] { base._columns }

    public var _writableColumns: [SQL.Column<Root>] { base._writableColumns }
}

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

extension SQL.Columns.Nullable {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.Columns.Case<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Case<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath].base
        return SQL.Columns.Case(
            base: SQL.Columns.Stored<Root, Member?>(
                column.name,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.QueryOutput.TableColumns, SQL.Columns.Variant<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Variant<Root, Member> {
        let column = Values.QueryOutput.columns[keyPath: keyPath].base
        return SQL.Columns.Variant(
            base: SQL.Columns.Group<Root, Member?>(
                column.groupName,
                keyPath: base.keyPath.appending(
                    path: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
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

public enum _CaseColumn<Root: SQL.Table, Value> {
}

extension _CaseColumn {
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput?>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.Columns.Case<Root, Value>
    where Value: SQL.Query.Representable & SQL.Query.Bindable {
        SQL.Columns.Case(base: SQL.Columns.Stored(name, keyPath: keyPath(), default: defaultValue()))
    }

    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput?>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.Columns.Variant<Root, Value>
    where Value: SQL.Query.Representable, Value: SQL.Table, Value.QueryOutput: SQL.Table {
        SQL.Columns.Variant(base: SQL.Columns.Group(name, keyPath: keyPath(), default: defaultValue()))
    }
}

extension SQL.Columns.Group {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Case<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Case<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.Columns.Case(
            base: SQL.Columns.Stored<Root, Member?>(
                column.name,
                keyPath: self.keyPath.appending(path: column.keyPath)
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Variant<Values.QueryOutput, Member>
        >
    ) -> SQL.Columns.Variant<Root, Member> {
        let column = Values.columns[keyPath: keyPath]
        return SQL.Columns.Variant(
            base: SQL.Columns.Group<Root, Member?>(
                column.groupName,
                keyPath: self.keyPath.appending(path: column.keyPath)
            )
        )
    }
}

extension SQL.Updates {
    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Case<Base, Payload>>
    ) -> any SQL.Query.Expression<Payload?> {
        Base.columns[keyPath: keyPath]
    }

    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Case<Base, Payload>>
    ) -> any SQL.Query.Expression<Payload> {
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
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Case<Base, Payload>>
    ) -> Payload.QueryOutput {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }

    public subscript<Payload>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Variant<Base, Payload>>
    ) -> any SQL.Query.Expression<Payload> {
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
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Variant<Base, Payload>>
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
            Payload.TableColumns, SQL.Columns.Stored<Payload.QueryOutput, Member>
        >
    ) -> any SQL.Query.Expression<Member> {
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
            Payload.TableColumns, SQL.Columns.Group<Payload.QueryOutput, Member>
        >
    ) -> _CaseGroupUpdate<Member> {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }
}

extension SQL.Updates.Group {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Case<Values.QueryOutput, Member>
        >
    ) -> any SQL.Query.Expression<Member?> {
        group[dynamicMember: keyPath]
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Case<Values.QueryOutput, Member>
        >
    ) -> any SQL.Query.Expression<Member> {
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
            Values.TableColumns, SQL.Columns.Case<Values.QueryOutput, Member>
        >
    ) -> Member.QueryOutput {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Variant<Values.QueryOutput, Member>
        >
    ) -> any SQL.Query.Expression<Member> {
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
            Values.TableColumns, SQL.Columns.Variant<Values.QueryOutput, Member>
        >
    ) -> _CaseGroupUpdate<Member> {
        get { _CaseGroupUpdate() }
        set {}
    }
}

extension SQL.Aliased.TableColumns {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Case<Base, Member>>
    ) -> SQL.Columns.Case<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Case(
            base: SQL.Columns.Stored(
                column.name,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Variant<Base, Member>>
    ) -> SQL.Columns.Variant<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Variant(
            base: SQL.Columns.Group(
                column.groupName,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        )
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Case")
    public typealias CaseColumn<Root: SQL.Table, Payload: SQL.Query.Representable & SQL.Query.Bindable> = SQL.Columns.Case<Root, Payload>

    @available(*, deprecated, renamed: "SQL.Columns.Variant")
    public typealias CaseColumnGroup<Root: SQL.Table, Payload: SQL.Table> = SQL.Columns.Variant<Root, Payload> where Payload.QueryOutput: SQL.Table
}
