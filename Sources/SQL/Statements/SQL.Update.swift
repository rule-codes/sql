// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_Foundation

extension SQL.Table {
    public static func update(
        set updates: (inout SQL.Updates<Self>) -> Void
    ) -> SQL.UpdateOf<Self> {
        SQL.Where().update(set: updates)
    }
}

extension SQL.PrimaryKeyedTable {
    public static func update(
        _ row: Self
    ) -> SQL.UpdateOf<Self> {
        update { updates in
            for column in TableColumns.writableColumns
            where !columns.primaryKey._names.contains(column.name) {
                updates.set(column, column.render(row))
            }
        }
        .where {
            $0.primaryKey.eq(PrimaryKey(queryOutput: row[keyPath: $0.primaryKey.keyPath]))
        }
    }
}

extension SQL {
    public struct Update<From: SQL.Table, Returning> {
        var isEmpty: Bool
        var conflictResolution: ISO.`9075`.Fragment?
        var updates: SQL.Updates<From>
        var `where`: [ISO.`9075`.Fragment]
        var returning: [ISO.`9075`.Fragment]

        package init(
            isEmpty: Bool,
            conflictResolution: ISO.`9075`.Fragment? = nil,
            updates: SQL.Updates<From>,
            where: [ISO.`9075`.Fragment] = [],
            returning: [ISO.`9075`.Fragment] = []
        ) {
            self.isEmpty = isEmpty
            self.conflictResolution = conflictResolution
            self.updates = updates
            self.where = `where`
            self.returning = returning
        }
    }
}

extension SQL.Update {
    public func returning<R>(fragments: [ISO.`9075`.Fragment]) -> SQL.Update<From, R> {
        SQL.Update<From, R>(
            isEmpty: isEmpty,
            conflictResolution: conflictResolution,
            updates: updates,
            where: `where`,
            returning: fragments
        )
    }

    public func `where`(
        _ keyPath: KeyPath<From.TableColumns, some SQL.QueryExpression<some _OptionalPromotable<Bool?>>>
    ) -> Self {
        var update = self
        update.where.append(From.columns[keyPath: keyPath].queryFragment)
        return update
    }

    @_disfavoredOverload
    public func `where`(
        _ predicate: (From.TableColumns) -> some SQL.QueryExpression<some _OptionalPromotable<Bool?>>
    ) -> Self {
        var update = self
        update.where.append(predicate(From.columns).queryFragment)
        return update
    }

    public func `where`(
        @SQL.QueryFragmentBuilder<Bool> _ predicate: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self {
        var update = self
        update.where.append(contentsOf: predicate(From.columns))
        return update
    }
}

extension SQL {
    public typealias UpdateOf<Base: SQL.Table> = SQL.Update<Base, ()>
}

extension SQL.Update: SQL.Statement {
    public typealias QueryValue = Returning

    public var query: ISO.`9075`.Fragment {
        guard !isEmpty, !updates.isEmpty
        else { return "" }

        var query: ISO.`9075`.Fragment = "UPDATE "
        if let conflictResolution {
            query.append("\(conflictResolution) ")
        }
        if let schemaName = From.schemaName {
            query.append("\(quote: schemaName).")
        }
        query.append("\(quote: From.tableName)")
        if let tableAlias = From.tableAlias {
            query.append(" AS \(quote: tableAlias)")
        }
        query.append("\(.newlineOrSpace)\(updates)")
        if !`where`.isEmpty {
            let `where`: ISO.`9075`.Fragment = `where`.map { "(\($0))" }.joined(separator: " AND ")
            query.append("\(.newlineOrSpace)WHERE \(`where`)")
        }
        if !returning.isEmpty {
            query.append("\(.newlineOrSpace)RETURNING \(returning.joined(separator: ", "))")
        }
        return query
    }
}

extension SQL.Update {
    public func _modifying(_ clause: ISO.`9075`.Fragment) -> Self {
        var update = self
        update.conflictResolution = clause
        return update
    }
}
