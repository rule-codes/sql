// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_2

extension SQL.Table {
    public static func update(
        set updates: (inout SQL.Updates<Self>) -> Void
    ) -> SQL.UpdateOf<Self> {
        SQL.Where().update(set: updates)
    }
}

extension SQL.Keyed.Table {
    public static func update(
        _ row: Self
    ) -> SQL.UpdateOf<Self> {
        update { updates in
            for column in Definition.writable
            where !columns.primaryKey._names.contains(column.name) {
                updates.set(column, column.render(row))
            }
        }
        .where {
            $0.primaryKey.eq(PrimaryKey(output: row[keyPath: $0.primaryKey.keyPath]))
        }
    }
}

extension SQL {
    public struct Update<From: SQL.Table, Returning> {
        var isEmpty: Bool
        var conflictResolution: ISO.`9075`.`2`.Fragment?
        var updates: SQL.Updates<From>
        var `where`: [ISO.`9075`.`2`.Fragment]
        var returning: [ISO.`9075`.`2`.Fragment]

        package init(
            isEmpty: Bool,
            conflictResolution: ISO.`9075`.`2`.Fragment? = nil,
            updates: SQL.Updates<From>,
            where: [ISO.`9075`.`2`.Fragment] = [],
            returning: [ISO.`9075`.`2`.Fragment] = []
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
    public func returning<R>(fragments: [ISO.`9075`.`2`.Fragment]) -> SQL.Update<From, R> {
        SQL.Update<From, R>(
            isEmpty: isEmpty,
            conflictResolution: conflictResolution,
            updates: updates,
            where: `where`,
            returning: fragments
        )
    }

    public func `where`(
        _ keyPath: KeyPath<From.Definition, some SQL.Query.Expression<some _OptionalPromotable<Bool?>>>
    ) -> Self {
        var update = self
        update.where.append(From.columns[keyPath: keyPath].fragment)
        return update
    }

    @_disfavoredOverload
    public func `where`(
        _ predicate: (From.Definition) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> Self {
        var update = self
        update.where.append(predicate(From.columns).fragment)
        return update
    }

    public func `where`(
        @SQL.Query.Builder<Bool> _ predicate: (From.Definition) -> [ISO.`9075`.`2`.Fragment]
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

    public var query: ISO.`9075`.`2`.Fragment {
        guard !isEmpty, !updates.isEmpty
        else { return "" }

        var query: ISO.`9075`.`2`.Fragment = "UPDATE "
        if let conflictResolution {
            query.append("\(conflictResolution) ")
        }
        if let schema = From.primary.schema {
            query.append("\(quote: schema).")
        }
        query.append("\(quote: From.primary.name)")
        if let correlation = From.primary.correlation {
            query.append(" AS \(quote: correlation)")
        }
        query.append("\(.newline)\(updates)")
        if !`where`.isEmpty {
            let `where`: ISO.`9075`.`2`.Fragment = `where`.map { "(\($0))" }.joined(separator: " AND ")
            query.append("\(.newline)WHERE \(`where`)")
        }
        if !returning.isEmpty {
            query.append("\(.newline)RETURNING \(returning.joined(separator: ", "))")
        }
        return query
    }
}

extension SQL.Update {
    public func _modifying(_ clause: ISO.`9075`.`2`.Fragment) -> Self {
        var update = self
        update.conflictResolution = clause
        return update
    }
}

extension SQL.Update {
    public func returning<QueryValue: SQL.Query.Representable>(
        _ selection: (From.Definition) -> SQL.Columns.Stored<From, QueryValue>
    ) -> SQL.Update<From, QueryValue> {
        returning(fragments: [selection(From.columns).returning])
    }

    @_disfavoredOverload
    public func returning<each QueryValue: SQL.Query.Representable>(
        _ selection: (From.Definition) -> (repeat SQL.Columns.Stored<From, each QueryValue>)
    ) -> SQL.Update<From, (repeat each QueryValue)> {
        let columns = selection(From.columns)
        var fragments: [ISO.`9075`.`2`.Fragment] = []
        for column in repeat each columns {
            fragments.append(column.returning)
        }
        return returning(fragments: fragments)
    }

    @_disfavoredOverload
    public func returning<each Value: SQL.Query.Expression>(
        _ selection: (From.Definition) -> (repeat each Value)
    ) -> SQL.Update<From, (repeat (each Value).QueryValue)>
    where repeat (each Value).QueryValue: SQL.Query.Representable {
        returning(
            fragments: $_isSelecting.withValue(true) {
                let values = selection(From.columns)
                var fragments: [ISO.`9075`.`2`.Fragment] = []
                for value in repeat each values {
                    fragments.append(value.fragment)
                }
                return fragments
            }
        )
    }

    public func returning(_ selection: (From.Definition) -> From.Definition) -> SQL.Update<From, From> {
        returning(fragments: From.Definition.all.map(\.returning))
    }
}
