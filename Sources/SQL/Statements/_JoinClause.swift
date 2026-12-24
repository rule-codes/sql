public import ISO_9075_2

public struct _JoinClause: SQL.Query.Expression, Sendable {
    let constraint: ISO.`9075`.`2`.Fragment
    let `operator`: ISO.`9075`.`2`.Fragment?
    let tableAlias: String?
    let tableColumns: ISO.`9075`.`2`.Fragment
    let tableReference: ISO.`9075`.`2`.Fragment

    init<T: SQL.Table>(
        operator: Operator?,
        tableReference: ISO.`9075`.`2`.Fragment? = nil,
        table: T.Type,
        constraint: some SQL.Query.Expression<Bool>
    ) {
        self.constraint = constraint.fragment
        self.operator = `operator`?.fragment
        tableAlias = table.primary.correlation
        tableColumns = $_isSelecting.withValue(true) { table.columns.fragment }
        self.tableReference = tableReference ?? table.primary.fragment
    }

    private init(
        constraint: ISO.`9075`.`2`.Fragment,
        operator: ISO.`9075`.`2`.Fragment?,
        tableAlias: String?,
        tableColumns: ISO.`9075`.`2`.Fragment,
        tableReference: ISO.`9075`.`2`.Fragment
    ) {
        self.constraint = constraint
        self.operator = `operator`
        self.tableAlias = tableAlias
        self.tableColumns = tableColumns
        self.tableReference = tableReference
    }
}

extension _JoinClause {
    public typealias QueryValue = Never

    public var fragment: ISO.`9075`.`2`.Fragment {
        var query: ISO.`9075`.`2`.Fragment = ""
        if let `operator` {
            query.append("\(`operator`) ")
        }
        query.append("JOIN \(tableReference) ")
        if let tableAlias {
            query.append("AS \(quote: tableAlias) ")
        }
        query.append("ON \(constraint)")
        return query
    }

    func aliasing<T: SQL.Table, Name: SQL.Alias>(
        _ table: T.Type,
        as alias: Name.Type
    ) -> Self {
        Self(
            constraint: constraint.aliasing(table, as: alias),
            operator: `operator`,
            tableAlias: tableAlias,
            tableColumns: tableColumns.aliasing(table, as: alias),
            tableReference: tableReference.aliasing(table, as: alias)
        )
    }
}
