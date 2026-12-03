public import ISO_9075_Foundation

extension SQL {
    @dynamicMemberLookup
    public struct UpdatesGroup<Base: SQL.Table, Values: SQL.Table> where Values.QueryOutput: SQL.Table {
        package let group: SQL.ColumnGroup<Base, Values>
        package var updates: [(String, ISO.`9075`.Fragment)] = []

        package init(group: SQL.ColumnGroup<Base, Values>) {
            self.group = group
        }
    }
}

extension SQL.UpdatesGroup {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.TableColumn<Values.QueryOutput, Member>>
    ) -> any SQL.QueryExpression<Member> {
        get { group[dynamicMember: keyPath] }
        set { updates.append((group[dynamicMember: keyPath].name, newValue.queryFragment)) }
    }

    @_disfavoredOverload
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.TableColumn<Values.QueryOutput, Member>>
    ) -> SQL.Expression<Member> {
        get { SQL.Expression(group[dynamicMember: keyPath]) }
        set { updates.append((group[dynamicMember: keyPath].name, newValue.queryFragment)) }
    }

    @_disfavoredOverload
    @available(
        *,
        unavailable,
        message: """
            Use '#bind' to explicitly wrap this value in a query expression: '$0.column = #bind(value)'
            """
    )
    public subscript<Member: SQL.QueryExpression>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.TableColumn<Values.QueryOutput, Member>>
    ) -> Member.QueryOutput {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.ColumnGroup<Values.QueryOutput, Member>>
    ) -> SQL.UpdatesGroup<Base, Member> {
        get { SQL.UpdatesGroup<Base, Member>(group: group[dynamicMember: keyPath]) }
        set { updates.append(contentsOf: newValue.updates) }
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.OptionalColumnGroup<Values.QueryOutput, Member>
        >
    ) -> SQL.UpdatesGroup<Base, Member?> {
        get { SQL.UpdatesGroup<Base, Member?>(group: group[dynamicMember: keyPath].base) }
        set { updates.append(contentsOf: newValue.updates) }
    }

    @_disfavoredOverload
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.ColumnGroup<Values.QueryOutput, Member>>
    ) -> Member.QueryOutput {
        @available(
            *,
            unavailable,
            message: """
                Use '#bind' to explicitly wrap this value in a query expression: '$0.column = #bind(value)'
                """
        )
        get { fatalError("An update only writes this column; it never reads it.") }
        set {
            let row = Member(queryOutput: newValue)
            updates.append(
                contentsOf: Member.TableColumns.writableColumns.map { ($0.name, $0.render(row)) }
            )
        }
    }
}
