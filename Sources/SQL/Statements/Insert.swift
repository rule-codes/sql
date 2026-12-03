public import ISO_9075_Foundation

extension SQL.Table {
    public typealias Excluded = SQL.TableAlias<Self, _ExcludedName>.TableColumns

    public static func insert(
        _ columns: (TableColumns) -> TableColumns = { $0 },
        @SQL.InsertValuesBuilder<Self> values: () -> SQL.ValuesRows<Self>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<Self> values: () -> SQL.ValuesRows<Self>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>) -> Void)? = nil,
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<Self> values: () -> SQL.ValuesRows<Self>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<Self> values: () -> SQL.ValuesRows<Self>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<(V1.Value, repeat (each V2).Value)>
        values: () -> SQL.ValuesRows<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<(V1.Value, repeat (each V2).Value)>
        values: () -> SQL.ValuesRows<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>) -> Void)? = nil,
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<(V1.Value, repeat (each V2).Value)>
        values: () -> SQL.ValuesRows<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<(V1.Value, repeat (each V2).Value)>
        values: () -> SQL.ValuesRows<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.InsertValuesBuilder<(repeat (each Value).Value)>
        values: () -> SQL.ValuesRows<(repeat (each Value).Value)>,
        onConflict conflictTargets: (TableColumns) -> (repeat each ConflictTarget)?,
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)? = nil,
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<V1.Value>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)? = nil,
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<(V1.Value, repeat (each V2).Value)>,
        onConflictDoUpdate updates: ((inout SQL.Updates<Self>) -> Void)?,
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<V1.Value>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>, Excluded) -> Void = { _, _ in },
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<(V1.Value, repeat (each V2).Value)>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<V1.Value>,
        onConflict conflictTargets: (TableColumns) -> (T1, repeat each T2),
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: (inout SQL.Updates<Self>) -> Void,
        @SQL.QueryFragmentBuilder<Bool>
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
        select selection: () -> some SQL.PartialSelectStatement<(repeat (each Value).Value)>,
        onConflict conflictTargets: (TableColumns) -> (repeat each ConflictTarget)?,
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.QueryFragmentBuilder<Bool>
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
        @SQL.QueryFragmentBuilder<Bool>
        where targetFilter: (TableColumns) -> [ISO.`9075`.Fragment] = { _ in [] },
        doUpdate updates: ((inout SQL.Updates<Self>, Excluded) -> Void)?,
        @SQL.QueryFragmentBuilder<Bool>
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

extension SQL.PrimaryKeyedTable {
    public static func upsert(
        @SQL.InsertValuesBuilder<Self> values: () -> SQL.ValuesRows<Self>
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

        fileprivate init(
            conflictResolution: ISO.`9075`.Fragment?,
            columnNames: [String],
            conflictTargetColumnNames: [String],
            conflictTargetFilter: [ISO.`9075`.Fragment],
            values: InsertValues,
            updates: SQL.Updates<Into>?,
            updateFilter: [ISO.`9075`.Fragment],
            returning: [ISO.`9075`.Fragment]
        ) {
            self.conflictResolution = conflictResolution
            self.columnNames = columnNames
            self.conflictTargetColumnNames = conflictTargetColumnNames
            self.conflictTargetFilter = conflictTargetFilter
            self.values = values
            self.updates = updates
            self.updateFilter = updateFilter
            self.returning = returning
        }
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

extension SQL {
    @resultBuilder
    public enum InsertValuesBuilder<Value> {
        public static func buildExpression(_ expression: [Value]) -> SQL.ValuesRows<Value>
        where Value: SQL.Table {
            SQL.ValuesRows(rows: _writableRows(expression), elements: [Value.writableValuesElement])
        }

        @_disfavoredOverload
        public static func buildExpression(_ expression: [Value.Draft]) -> SQL.ValuesRows<Value>
        where Value: SQL.Table, Value.Draft: SQL.TableDraft {
            SQL.ValuesRows(rows: _writableRows(expression), elements: [Value.Draft.writableValuesElement])
        }

        public static func buildExpression(_ expression: [Value.Draft]) -> SQL.ValuesRows<Value>
        where Value: SQL.PrimaryKeyedTable, Value.Draft: SQL.TableDraft {
            SQL.ValuesRows(
                rows: _writableRows(expression, primaryKeys: Set(Value.columns.primaryKey._names)),
                elements: [Value.Draft.writableValuesElement]
            )
        }

        @_disfavoredOverload
        public static func buildExpression<V: SQL.QueryExpression>(
            _ expression: [V]
        ) -> SQL.ValuesRows<Value>
        where
            Value == V.QueryValue,
            V.QueryValue: SQL.QueryRepresentable & SQL.QueryBindable
        {
            SQL.ValuesRows(
                rows: expression.map { [$0.queryFragment] },
                elements: SQL.ValuesElement.elements(for: Value.self)
            )
        }

        @_disfavoredOverload
        public static func buildExpression(
            _ expression: [Value.QueryOutput]
        ) -> SQL.ValuesRows<Value>
        where Value: SQL.QueryRepresentable & SQL.QueryBindable {
            SQL.ValuesRows(
                rows: expression.map { [Value(queryOutput: $0).queryFragment] },
                elements: SQL.ValuesElement.elements(for: Value.self)
            )
        }

        public static func buildExpression(_ expression: Value) -> SQL.ValuesRows<Value>
        where Value: SQL.Table {
            buildExpression([expression])
        }

        public static func buildExpression(_ expression: Value.Draft) -> SQL.ValuesRows<Value>
        where Value: SQL.Table, Value.Draft: SQL.TableDraft {
            buildExpression([expression])
        }

        public static func buildExpression(_ expression: Value.Draft) -> SQL.ValuesRows<Value>
        where Value: SQL.PrimaryKeyedTable, Value.Draft: SQL.TableDraft {
            buildExpression([expression])
        }

        @_disfavoredOverload
        public static func buildExpression<V: SQL.QueryExpression>(
            _ expression: V
        ) -> SQL.ValuesRows<Value>
        where
            Value == V.QueryValue,
            V.QueryValue: SQL.QueryRepresentable & SQL.QueryBindable
        {
            buildExpression([expression])
        }

        public static func buildExpression(
            _ expression: Value.QueryOutput
        ) -> SQL.ValuesRows<Value>
        where Value: SQL.QueryRepresentable & SQL.QueryBindable {
            buildExpression([expression])
        }

        @_disfavoredOverload
        public static func buildExpression<each V: SQL.QueryExpression>(
            _ expression: (repeat each V)
        ) -> SQL.ValuesRows<Value>
        where
            Value == (repeat (each V).QueryValue),
            repeat (each V).QueryValue: SQL.QueryRepresentable
        {
            var valueFragment: [ISO.`9075`.Fragment] = []
            for column in repeat each expression {
                valueFragment.append(column.queryFragment)
            }
            return SQL.ValuesRows(
                rows: [valueFragment],
                elements: SQL.ValuesElement.elements(for: repeat ((each V).QueryValue).self)
            )
        }

        public static func buildExpression<each V: SQL.QueryRepresentable & SQL.QueryBindable>(
            _ expression: (repeat (each V).QueryOutput)
        ) -> SQL.ValuesRows<Value>
        where Value == (repeat each V) {
            var valueFragment: [ISO.`9075`.Fragment] = []
            for (columnType, column) in repeat ((each V).self, each expression) {
                valueFragment.append(columnType.init(queryOutput: column).queryFragment)
            }
            return SQL.ValuesRows(
                rows: [valueFragment],
                elements: SQL.ValuesElement.elements(for: repeat (each V).self)
            )
        }

        public static func buildExpression(
            _ expression: Value.Selection
        ) -> SQL.ValuesRows<Value>
        where Value: SQL.Table {
            SQL.ValuesRows(
                rows: [expression.allColumns],
                elements: [Value.valuesElement]
            )
        }

        public static func buildExpression(
            _ expression: some SQL.TableExpression<Value>
        ) -> SQL.ValuesRows<Value>
        where Value: SQL.Table {
            SQL.ValuesRows(
                rows: [expression.allColumns],
                elements: [Value.valuesElement]
            )
        }

        public static func buildArray(_ components: [SQL.ValuesRows<Value>]) -> SQL.ValuesRows<Value> {
            var rows = SQL.ValuesRows<Value>(rows: [])
            rows.rows.reserveCapacity(components.reduce(0) { $0 + $1.rows.count })
            for component in components {
                rows.append(component)
            }
            return rows
        }

        public static func buildBlock(_ components: SQL.ValuesRows<Value>) -> SQL.ValuesRows<Value> {
            components
        }

        public static func buildEither(first component: SQL.ValuesRows<Value>) -> SQL.ValuesRows<Value> {
            component
        }

        public static func buildEither(second component: SQL.ValuesRows<Value>) -> SQL.ValuesRows<Value> {
            component
        }

        public static func buildLimitedAvailability(_ component: SQL.ValuesRows<Value>) -> SQL.ValuesRows<Value> {
            component
        }

        public static func buildOptional(_ component: SQL.ValuesRows<Value>?) -> SQL.ValuesRows<Value> {
            component ?? SQL.ValuesRows(rows: [])
        }

        public static func buildPartialBlock(first: SQL.ValuesRows<Value>) -> SQL.ValuesRows<Value> {
            first
        }

        public static func buildPartialBlock(
            accumulated: SQL.ValuesRows<Value>,
            next: SQL.ValuesRows<Value>
        ) -> SQL.ValuesRows<Value> {
            var rows = accumulated
            rows.append(next)
            return rows
        }
    }
}

private func _writableRows<T: SQL.Table>(_ values: [T], primaryKeys: Set<String> = []) -> [[ISO.`9075`.Fragment]] {
    values.map { value in T.TableColumns.writableColumns.map { $0.rendering(value, primaryKeys: primaryKeys) } }
}

public struct _ExcludedName: SQL.AliasName {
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
    static func select(_ statement: some SQL.PartialSelectStatement) -> Self {
        .selection(statement.query, hasUpsertParsingAmbiguity: statement._hasUpsertParsingAmbiguity)
    }
}

extension SQL.Table {
    public static func insertion(_ row: Self) -> SQL.InsertOf<Self> {
        insert { row }
    }
}
