public import ISO_9075_Foundation

extension SQL.Table {
    public typealias Excluded = SQL.Aliased<Self, _ExcludedName>.TableColumns

    public static func insert(
        _ columns: (TableColumns) -> TableColumns = { $0 },
        @SQL.Rows<Self>.Builder values: () -> SQL.Rows<Self>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        _insert(
            columnNames: TableColumns.writableColumns.map(\.name),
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
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
    ) -> SQL.InsertOf<Self> {
        withoutActuallyEscaping(updates) { updates in
            _insert(
                columnNames: TableColumns.writableColumns.map { $0.name },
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
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        doUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)? = nil,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)? = nil,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        doUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
        doUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.Query.Builder<Bool>
        where updateFilter: (TableColumns, Excluded) -> [ISO.`9075`.Fragment] = { _, _ in [] }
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
            updates: updates.map { updates in SQL.Updates { updates(&$0, Excluded.QueryValue.columns) }
            },
            updateFilter: updateFilter(Self.columns, Excluded.QueryValue.columns),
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
                    Draft.TableColumns.writableColumns,
                    Excluded.writableColumns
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
                "\(.newlineOrSpace)(\(columnNames.map { "\(quote: $0)" }.joined(separator: ", ")))"
            )
        }
        switch values {
        case .default:
            query.append("\(.newlineOrSpace)DEFAULT VALUES")

        case .selection(let select, let hasUpsertParsingAmbiguity):
            guard !select.isEmpty else { return "" }
            query.append("\(.newlineOrSpace)\(select)")
            if updates != nil, hasUpsertParsingAmbiguity {
                query.append("\(.newlineOrSpace)WHERE TRUE")
            }

        case .values(let values):
            guard !values.isEmpty else { return "" }
            query.append("\(.newlineOrSpace)VALUES\(.newlineOrSpace)")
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
            query.append("\(.newlineOrSpace)ON CONFLICT ")
            if !conflictTargetColumnNames.isEmpty {
                query.append("(")
                query.append(
                    conflictTargetColumnNames.map { "\(quote: $0)" }.joined(separator: ", ")
                )
                query.append(")\(.newlineOrSpace)")
                if !conflictTargetFilter.isEmpty {
                    query.append(
                        "WHERE \(conflictTargetFilter.joined(separator: " AND "))\(.newlineOrSpace)"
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
                        "\(.newlineOrSpace)WHERE \(updateFilter.joined(separator: " AND "))"
                    )
                }
            }
        } else {
            hasInvalidWhere = !updateFilter.isEmpty
        }
        if !returning.isEmpty {
            query.append("\(.newlineOrSpace)RETURNING \(returning.joined(separator: ", "))")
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

extension SQL.Rows {
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ expression: [Value]) -> SQL.Rows<Value>
        where Value: SQL.Table {
            SQL.Rows(rows: _writableRows(expression), elements: [Value.writableValuesElement])
        }

        @_disfavoredOverload
        public static func buildExpression(_ expression: [Value.Draft]) -> SQL.Rows<Value>
        where Value: SQL.Table, Value.Draft: SQL.Draft {
            SQL.Rows(rows: _writableRows(expression), elements: [Value.Draft.writableValuesElement])
        }

        public static func buildExpression(_ expression: [Value.Draft]) -> SQL.Rows<Value>
        where Value: SQL.Keyed.Table, Value.Draft: SQL.Draft {
            SQL.Rows(
                rows: _writableRows(expression, primaryKeys: Set(Value.columns.primaryKey._names)),
                elements: [Value.Draft.writableValuesElement]
            )
        }

        @_disfavoredOverload
        public static func buildExpression<V: SQL.Query.Expression>(
            _ expression: [V]
        ) -> SQL.Rows<Value>
        where
            Value == V.QueryValue,
            V.QueryValue: SQL.Query.Representable & SQL.Query.Bindable
        {
            SQL.Rows(
                rows: expression.map { [$0.queryFragment] },
                elements: SQL.Layout.elements(for: Value.self)
            )
        }

        @_disfavoredOverload
        public static func buildExpression(
            _ expression: [Value.QueryOutput]
        ) -> SQL.Rows<Value>
        where Value: SQL.Query.Representable & SQL.Query.Bindable {
            SQL.Rows(
                rows: expression.map { [Value(queryOutput: $0).queryFragment] },
                elements: SQL.Layout.elements(for: Value.self)
            )
        }

        public static func buildExpression(_ expression: Value) -> SQL.Rows<Value>
        where Value: SQL.Table {
            buildExpression([expression])
        }

        public static func buildExpression(_ expression: Value.Draft) -> SQL.Rows<Value>
        where Value: SQL.Table, Value.Draft: SQL.Draft {
            buildExpression([expression])
        }

        public static func buildExpression(_ expression: Value.Draft) -> SQL.Rows<Value>
        where Value: SQL.Keyed.Table, Value.Draft: SQL.Draft {
            buildExpression([expression])
        }

        @_disfavoredOverload
        public static func buildExpression<V: SQL.Query.Expression>(
            _ expression: V
        ) -> SQL.Rows<Value>
        where
            Value == V.QueryValue,
            V.QueryValue: SQL.Query.Representable & SQL.Query.Bindable
        {
            buildExpression([expression])
        }

        public static func buildExpression(
            _ expression: Value.QueryOutput
        ) -> SQL.Rows<Value>
        where Value: SQL.Query.Representable & SQL.Query.Bindable {
            buildExpression([expression])
        }

        @_disfavoredOverload
        public static func buildExpression<each V: SQL.Query.Expression>(
            _ expression: (repeat each V)
        ) -> SQL.Rows<Value>
        where
            Value == (repeat (each V).QueryValue),
            repeat (each V).QueryValue: SQL.Query.Representable
        {
            var valueFragment: [ISO.`9075`.Fragment] = []
            for column in repeat each expression {
                valueFragment.append(column.queryFragment)
            }
            return SQL.Rows(
                rows: [valueFragment],
                elements: SQL.Layout.elements(for: repeat ((each V).QueryValue).self)
            )
        }

        public static func buildExpression<each V: SQL.Query.Representable & SQL.Query.Bindable>(
            _ expression: (repeat (each V).QueryOutput)
        ) -> SQL.Rows<Value>
        where Value == (repeat each V) {
            var valueFragment: [ISO.`9075`.Fragment] = []
            for (columnType, column) in repeat ((each V).self, each expression) {
                valueFragment.append(columnType.init(queryOutput: column).queryFragment)
            }
            return SQL.Rows(
                rows: [valueFragment],
                elements: SQL.Layout.elements(for: repeat (each V).self)
            )
        }

        public static func buildExpression(
            _ expression: Value.Selection
        ) -> SQL.Rows<Value>
        where Value: SQL.Table {
            SQL.Rows(
                rows: [expression.allColumns],
                elements: [Value.valuesElement]
            )
        }

        public static func buildExpression(
            _ expression: some SQL.Selection<Value>
        ) -> SQL.Rows<Value>
        where Value: SQL.Table {
            SQL.Rows(
                rows: [expression.allColumns],
                elements: [Value.valuesElement]
            )
        }

        public static func buildArray(_ components: [SQL.Rows<Value>]) -> SQL.Rows<Value> {
            var rows = SQL.Rows<Value>(rows: [])
            rows.rows.reserveCapacity(components.reduce(0) { $0 + $1.rows.count })
            for component in components {
                rows.append(component)
            }
            return rows
        }

        public static func buildBlock(_ components: SQL.Rows<Value>) -> SQL.Rows<Value> {
            components
        }

        public static func buildEither(first component: SQL.Rows<Value>) -> SQL.Rows<Value> {
            component
        }

        public static func buildEither(second component: SQL.Rows<Value>) -> SQL.Rows<Value> {
            component
        }

        public static func buildLimitedAvailability(_ component: SQL.Rows<Value>) -> SQL.Rows<Value> {
            component
        }

        public static func buildOptional(_ component: SQL.Rows<Value>?) -> SQL.Rows<Value> {
            component ?? SQL.Rows(rows: [])
        }

        public static func buildPartialBlock(first: SQL.Rows<Value>) -> SQL.Rows<Value> {
            first
        }

        public static func buildPartialBlock(
            accumulated: SQL.Rows<Value>,
            next: SQL.Rows<Value>
        ) -> SQL.Rows<Value> {
            var rows = accumulated
            rows.append(next)
            return rows
        }
    }
}

private func _writableRows<T: SQL.Table>(_ values: [T], primaryKeys: Set<String> = []) -> [[ISO.`9075`.Fragment]] {
    values.map { value in T.TableColumns.writableColumns.map { $0.rendering(value, primaryKeys: primaryKeys) } }
}

public struct _ExcludedName: SQL.Alias {
}

extension _ExcludedName {
    public static var aliasName: String { "excluded" }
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

extension SQL {
    @available(*, deprecated, renamed: "SQL.Rows.Builder")
    public typealias InsertValuesBuilder<Value> = SQL.Rows<Value>.Builder
}
