public import ISO_9075_Foundation

extension SQL.Updates {
    @dynamicMemberLookup
    public struct Group<Values: SQL.Table> where Values.QueryOutput: SQL.Table {
        package let group: SQL.Columns.Group<Base, Values>
        package var updates: [(String, ISO.`9075`.Fragment)] = []

        package init(group: SQL.Columns.Group<Base, Values>) {
            self.group = group
        }
    }
}

extension SQL.Updates.Group {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.Columns.Stored<Values.QueryOutput, Member>>
    ) -> any SQL.Query.Expression<Member> {
        get { group[dynamicMember: keyPath] }
        set { updates.append((group[dynamicMember: keyPath].name, newValue.queryFragment)) }
    }

    @_disfavoredOverload
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.Columns.Stored<Values.QueryOutput, Member>>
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
    public subscript<Member: SQL.Query.Expression>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.Columns.Stored<Values.QueryOutput, Member>>
    ) -> Member.QueryOutput {
        get { fatalError("An update only writes this column; it never reads it.") }
        set {}
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.Columns.Group<Values.QueryOutput, Member>>
    ) -> SQL.Updates<Base>.Group<Member> {
        get { SQL.Updates<Base>.Group<Member>(group: group[dynamicMember: keyPath]) }
        set { updates.append(contentsOf: newValue.updates) }
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Values.TableColumns, SQL.Columns.Nullable<Values.QueryOutput, Member>
        >
    ) -> SQL.Updates<Base>.Group<Member?> {
        get { SQL.Updates<Base>.Group<Member?>(group: group[dynamicMember: keyPath].base) }
        set { updates.append(contentsOf: newValue.updates) }
    }

    @_disfavoredOverload
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Values.TableColumns, SQL.Columns.Group<Values.QueryOutput, Member>>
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

extension SQL {
    @available(*, deprecated, renamed: "SQL.Updates.Group")
    public typealias UpdatesGroup<Base: SQL.Table, Values: SQL.Table> = SQL.Updates<Base>.Group<Values> where Values.QueryOutput: SQL.Table
}
