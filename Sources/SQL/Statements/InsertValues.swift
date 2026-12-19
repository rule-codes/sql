public import ISO_9075

extension SQL.Table {
    public static func insert(
        _ columns: (TableColumns) -> TableColumns = { $0 },
        @SQL.Rows<Self>.Builder values: () -> SQL.Rows<Self>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        _insert(
            columnNames: TableColumns.writable.map(\.name),
            values: .values(values().rows),
            onConflict: { _ -> ()? in nil },
            where: { _ in return [] },
            doUpdate: updates,
            where: updateFilter
        )
    }

    public static func insert(
        _ columns: (TableColumns) -> TableColumns = { $0 },
        @SQL.Rows<Self>.Builder values: () -> SQL.Rows<Self>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>) -> Void)? = nil,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] }
    ) -> SQL.InsertOf<Self> {
        insert(
            columns,
            values: values,
            onConflictDoUpdate: updates.map { updates in { row, _ in updates(&row) } },
            where: { columns, _ in return updateFilter(columns) }
        )
    }

    public static func insert<T1: _TableColumnExpression, each T2: _TableColumnExpression>(
        _ columns: (TableColumns) -> TableColumns = { $0 },
        @SQL.Rows<Self>.Builder values: () -> SQL.Rows<Self>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        withoutActuallyEscaping(updates) { updates in
            _insert(
                columnNames: TableColumns.writable.map { $0.name },
                values: .values(values().rows),
                onConflict: conflictTargets,
                where: targetFilter,
                doUpdate: updates,
                where: updateFilter
            )
        }
    }

    public static func insert<T1: _TableColumnExpression, each T2: _TableColumnExpression>(
        _ columns: (TableColumns) -> TableColumns = { $0 },
        @SQL.Rows<Self>.Builder values: () -> SQL.Rows<Self>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] }
    ) -> SQL.InsertOf<Self> {
        insert(
            columns,
            values: values,
            onConflict: conflictTargets,
            where: targetFilter,
            doUpdate: { row, _ in updates(&row) },
            where: { row, _ in return updateFilter(row) }
        )
    }

    public static func insert<V1: _TableColumnExpression, each V2: _TableColumnExpression>(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        @SQL.Rows<(V1.Value, repeat (each V2).Value)>.Builder
        values: () -> SQL.Rows<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        _insert(
            columns,
            values: values,
            onConflict: { _ -> ()? in nil },
            where: { _ in return [] },
            doUpdate: updates,
            where: updateFilter
        )
    }

    public static func insert<V1: _TableColumnExpression, each V2: _TableColumnExpression>(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        @SQL.Rows<(V1.Value, repeat (each V2).Value)>.Builder
        values: () -> SQL.Rows<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>) -> Void)? = nil,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] }
    ) -> SQL.InsertOf<Self> {
        insert(
            columns,
            values: values,
            onConflictDoUpdate: updates.map { updates in { row, _ in updates(&row) } },
            where: { columns, _ in return updateFilter(columns) }
        )
    }

    public static func insert<
        V1: _TableColumnExpression,
        each V2: _TableColumnExpression,
        T1: _TableColumnExpression,
        each T2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        @SQL.Rows<(V1.Value, repeat (each V2).Value)>.Builder
        values: () -> SQL.Rows<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        withoutActuallyEscaping(updates) { updates in
            _insert(
                columns,
                values: values,
                onConflict: conflictTargets,
                where: targetFilter,
                doUpdate: updates,
                where: updateFilter
            )
        }
    }

    public static func insert<
        V1: _TableColumnExpression,
        each V2: _TableColumnExpression,
        T1: _TableColumnExpression,
        each T2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        @SQL.Rows<(V1.Value, repeat (each V2).Value)>.Builder
        values: () -> SQL.Rows<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] }
    ) -> SQL.InsertOf<Self> {
        insert(
            columns,
            values: values,
            onConflict: conflictTargets,
            where: targetFilter,
            doUpdate: { row, _ in updates(&row) },
            where: { row, _ in return updateFilter(row) }
        )
    }

    private static func _insert<
        each Value: _TableColumnExpression,
        each ConflictTarget: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (repeat each Value),
        @SQL.Rows<(repeat (each Value).Value)>.Builder
        values: () -> SQL.Rows<(repeat (each Value).Value)>,
        onConflict conflictTargets: (TableColumns) -> (repeat each ConflictTarget)?,
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: ((inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        var columnNames: [String] = []
        for column in repeat each columns(Self.columns) {
            columnNames.append(contentsOf: column._names)
        }
        return _insert(
            columnNames: columnNames,
            values: .values(values().rows),
            onConflict: conflictTargets,
            where: targetFilter,
            doUpdate: updates,
            where: updateFilter
        )
    }

    public static func insert<
        V1: _TableColumnExpression,
        each V2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        select selection: () -> some SQL.Query.Partial<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void)? = nil,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        _insert(
            columns,
            select: selection,
            onConflict: { _ -> ()? in nil },
            where: { _ in return [] },
            doUpdate: updates,
            where: updateFilter
        )
    }

    public static func insert<V1: _TableColumnExpression>(
        _ columns: (TableColumns) -> V1,
        select selection: () -> some SQL.Query.Partial<V1.Value>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void)? = nil,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        _insert(
            columns,
            select: selection,
            onConflict: { _ -> ()? in nil },
            where: { _ in return [] },
            doUpdate: updates,
            where: updateFilter
        )
    }

    public static func insert<
        V1: _TableColumnExpression,
        each V2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        select selection: () -> some SQL.Query.Partial<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] }
    ) -> SQL.InsertOf<Self> {
        insert(
            columns,
            select: selection,
            onConflictDoUpdate: updates.map { updates in { row, _ in updates(&row) } },
            where: { columns, _ in return updateFilter(columns) }
        )
    }

    public static func insert<
        V1: _TableColumnExpression,
        each V2: _TableColumnExpression,
        T1: _TableColumnExpression,
        each T2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        select selection: () -> some SQL.Query.Partial<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        withoutActuallyEscaping(updates) { updates in
            _insert(
                columns,
                select: selection,
                onConflict: conflictTargets,
                where: targetFilter,
                doUpdate: updates,
                where: updateFilter
            )
        }
    }

    public static func insert<
        V1: _TableColumnExpression,
        T1: _TableColumnExpression,
        each T2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> V1,
        select selection: () -> some SQL.Query.Partial<V1.Value>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        withoutActuallyEscaping(updates) { updates in
            _insert(
                columns,
                select: selection,
                onConflict: conflictTargets,
                where: targetFilter,
                doUpdate: updates,
                where: updateFilter
            )
        }
    }

    public static func insert<
        V1: _TableColumnExpression,
        each V2: _TableColumnExpression,
        T1: _TableColumnExpression,
        each T2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (V1, repeat each V2),
        select selection: () -> some SQL.Query.Partial<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] }
    ) -> SQL.InsertOf<Self> {
        insert(
            columns,
            select: selection,
            onConflict: conflictTargets,
            where: targetFilter,
            doUpdate: { row, _ in updates(&row) },
            where: { row, _ in return updateFilter(row) }
        )
    }

    public static func insert<
        V1: _TableColumnExpression,
        T1: _TableColumnExpression,
        each T2: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> V1,
        select selection: () -> some SQL.Query.Partial<V1.Value>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] }
    ) -> SQL.InsertOf<Self> {
        insert(
            columns,
            select: selection,
            onConflict: conflictTargets,
            where: targetFilter,
            doUpdate: { row, _ in updates(&row) },
            where: { columns, _ in return updateFilter(columns) }
        )
    }

    private static func _insert<
        each Value: _TableColumnExpression,
        each ConflictTarget: _TableColumnExpression
    >(
        _ columns: (TableColumns) -> (repeat each Value),
        select selection: () -> some SQL.Query.Partial<(repeat (each Value).Value)>,
        onConflict conflictTargets: (TableColumns) -> (repeat each ConflictTarget)?,
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: ((inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        var columnNames: [String] = []
        for column in repeat each columns(Self.columns) {
            columnNames.append(contentsOf: column._names)
        }
        return _insert(
            columnNames: columnNames,
            values: .select(selection()),
            onConflict: conflictTargets,
            where: targetFilter,
            doUpdate: updates,
            where: updateFilter
        )
    }

    public static func insert() -> SQL.InsertOf<Self> {
        _insert(
            columnNames: [],
            values: .default,
            onConflict: { _ -> ()? in nil },
            where: { _ in return [] },
            doUpdate: nil,
            where: { _, _ in return [] }
        )
    }

    fileprivate static func _insert<each ConflictTarget: _TableColumnExpression>(
        columnNames: [String],
        values: InsertValues,
        onConflict conflictTargets: (TableColumns) -> (repeat each ConflictTarget)?,
        @SQL.Query.Builder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: ((inout SQL.Updates<Self>, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, SQL.Aliased<Self, _ExcludedName>.TableColumns) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        var conflictTargetColumnNames: [String] = []
        if let conflictTargets = conflictTargets(Self.columns) {
            for column in repeat each conflictTargets {
                conflictTargetColumnNames.append(contentsOf: column._names)
            }
        }
        return SQL.Insert(
            conflictResolution: nil,
            columnNames: columnNames,
            conflictTargetColumnNames: conflictTargetColumnNames,
            conflictTargetFilter: targetFilter(Self.columns),
            values: values,
            updates: updates.map { updates in SQL.Updates { updates(&$0, SQL.Aliased<Self, _ExcludedName>.columns) }
            },
            updateFilter: updateFilter(Self.columns, SQL.Aliased<Self, _ExcludedName>.columns),
            returning: []
        )
    }
}

extension SQL.Keyed.Table {
    public static func upsert(
        @SQL.Rows<Self>.Builder values: () -> SQL.Rows<Self>
    ) -> SQL.InsertOf<Self> {
        insert(
            values: values,
            onConflict: { $0.primaryKey },
            doUpdate: { updates, _ in
                for (column, excluded) in zip(
                    Draft.TableColumns.writable,
                    SQL.Aliased<Self, _ExcludedName>.TableColumns.writable
                )
                where !columns.primaryKey._names.contains(column.name) {
                    updates.updates.append((column.name, excluded.queryFragment))
                }
            }
        )
    }
}

private enum InsertValues {
    case `default`
    case values([[ISO.`9075`.Fragment]])
    case selection(ISO.`9075`.Fragment, hasUpsertParsingAmbiguity: Bool)
}

extension SQL {
    public struct Insert<Into: SQL.Table, Returning> {
        var conflictResolution: ISO.`9075`.Fragment?
        var columnNames: [String]
        var conflictTargetColumnNames: [String]
        var conflictTargetFilter: [ISO.`9075`.Fragment]
        fileprivate var values: InsertValues
        var updates: SQL.Updates<Into>?
        var updateFilter: [ISO.`9075`.Fragment]
        var returning: [ISO.`9075`.Fragment]
    }
}

extension SQL.Insert {
    public func returning<R>(fragments: [ISO.`9075`.Fragment]) -> SQL.Insert<Into, R> {
        SQL.Insert<Into, R>(
            conflictResolution: conflictResolution,
            columnNames: columnNames,
            conflictTargetColumnNames: conflictTargetColumnNames,
            conflictTargetFilter: conflictTargetFilter,
            values: values,
            updates: updates,
            updateFilter: updateFilter,
            returning: fragments
        )
    }
}

extension SQL.Insert: SQL.Statement {
    public typealias QueryValue = Returning
    public typealias From = Into

    public var query: ISO.`9075`.Fragment {
        var query: ISO.`9075`.Fragment = "INSERT"
        if let conflictResolution {
            query.append(" \(conflictResolution)")
        }
        query.append(" INTO ")
        if let schemaName = Into.schemaName {
            query.append("\(quote: schemaName).")
        }
        query.append("\(quote: Into.tableName)")
        if let tableAlias = Into.tableAlias {
            query.append(" AS \(quote: tableAlias)")
        }
        if !columnNames.isEmpty {
            query.append(
                "\(.newline)(\(columnNames.map { "\(quote: $0)" }.joined(separator: ", ")))"
            )
        }
        switch values {
        case .default:
            query.append("\(.newline)DEFAULT VALUES")

        case .selection(let select, let hasUpsertParsingAmbiguity):
            guard !select.isEmpty else { return "" }
            query.append("\(.newline)\(select)")
            if updates != nil, hasUpsertParsingAmbiguity {
                query.append("\(.newline)WHERE TRUE")
            }

        case .values(let values):
            guard !values.isEmpty else { return "" }
            query.append("\(.newline)VALUES\(.newline)")
            let values: [ISO.`9075`.Fragment] = values.map {
                var value: ISO.`9075`.Fragment = "("
                value.append($0.joined(separator: ", "))
                value.append(")")
                return value
            }
            query.append(values.joined(separator: ", "))
        }

        var hasInvalidWhere = false
        if let updates {
            query.append("\(.newline)ON CONFLICT ")
            if !conflictTargetColumnNames.isEmpty {
                query.append("(")
                query.append(
                    conflictTargetColumnNames.map { "\(quote: $0)" }.joined(separator: ", ")
                )
                query.append(")\(.newline)")
                if !conflictTargetFilter.isEmpty {
                    query.append(
                        "WHERE \(conflictTargetFilter.joined(separator: " AND "))\(.newline)"
                    )
                }
            }
            query.append("DO ")
            if updates.isEmpty {
                query.append("NOTHING")
                hasInvalidWhere = !updateFilter.isEmpty
            } else {
                query.append("UPDATE \(bind: updates)")
                if !updateFilter.isEmpty {
                    query.append(
                        "\(.newline)WHERE \(updateFilter.joined(separator: " AND "))"
                    )
                }
            }
        } else {
            hasInvalidWhere = !updateFilter.isEmpty
        }
        if !returning.isEmpty {
            query.append("\(.newline)RETURNING \(returning.joined(separator: ", "))")
        }
        if hasInvalidWhere {
            let failure = ISO.`9075`.Value.Failure(
                "Insert statement has an update 'where' without 'DO UPDATE' assignments: \(updateFilter.joined(separator: " AND ").debugDescription)"
            )
            query.append(ISO.`9075`.Fragment(segments: [.value(.invalid(failure))]))
        }
        return query
    }
}

extension SQL {
    public typealias InsertOf<Into: SQL.Table> = SQL.Insert<Into, ()>
}

func _writableRows<T: SQL.Table>(_ values: [T], primaryKeys: Set<String> = []) -> [[ISO.`9075`.Fragment]] {
    values.map { value in T.TableColumns.writable.map { $0.rendering(value, primaryKeys: primaryKeys) } }
}

extension SQL.Table {
    package static func _insert(columnNames: [String], rows: [[ISO.`9075`.Fragment]]) -> SQL.InsertOf<Self> {
        SQL.Insert(
            conflictResolution: nil,
            columnNames: columnNames,
            conflictTargetColumnNames: [],
            conflictTargetFilter: [],
            values: .values(rows),
            updates: nil,
            updateFilter: [],
            returning: []
        )
    }
}

extension SQL.Insert {
    public func _modifying(_ clause: ISO.`9075`.Fragment) -> Self {
        var insert = self
        insert.conflictResolution = clause
        return insert
    }
}

extension InsertValues {
    static func select(_ statement: some SQL.Query.Partial) -> Self {
        .selection(statement.query, hasUpsertParsingAmbiguity: statement._hasUpsertParsingAmbiguity)
    }
}

extension SQL.Table {
    public static func insertion(_ row: Self) -> SQL.InsertOf<Self> {
        insert { row }
    }
}

extension SQL.Insert {
    public func returning<QueryValue: SQL.Query.Representable>(
        _ selection: (Into.TableColumns) -> SQL.Columns.Stored<Into, QueryValue>
    ) -> SQL.Insert<Into, QueryValue> {
        returning(fragments: [selection(Into.columns).returning])
    }

    @_disfavoredOverload
    public func returning<each QueryValue: SQL.Query.Representable>(
        _ selection: (Into.TableColumns) -> (repeat SQL.Columns.Stored<Into, each QueryValue>)
    ) -> SQL.Insert<Into, (repeat each QueryValue)> {
        let columns = selection(Into.columns)
        var fragments: [ISO.`9075`.Fragment] = []
        for column in repeat each columns {
            fragments.append(column.returning)
        }
        return returning(fragments: fragments)
    }

    @_disfavoredOverload
    public func returning<each Value: SQL.Query.Expression>(
        _ selection: (Into.TableColumns) -> (repeat each Value)
    ) -> SQL.Insert<Into, (repeat (each Value).QueryValue)>
    where repeat (each Value).QueryValue: SQL.Query.Representable {
        returning(
            fragments: $_isSelecting.withValue(true) {
                let values = selection(Into.columns)
                var fragments: [ISO.`9075`.Fragment] = []
                for value in repeat each values {
                    fragments.append(value.queryFragment)
                }
                return fragments
            }
        )
    }

    public func returning(_ selection: (Into.TableColumns) -> Into.TableColumns) -> SQL.Insert<Into, Into> {
        returning(fragments: Into.TableColumns.all.map(\.returning))
    }
}
