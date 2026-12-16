// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075

extension SQL.Table {
    public static func delete() -> SQL.DeleteOf<Self> {
        SQL.Where().delete()
    }
}

extension SQL.Keyed.Table {
    public static func delete(_ row: Self) -> SQL.DeleteOf<Self> {
        delete()
            .where {
                $0.primaryKey.eq(PrimaryKey(queryOutput: row[keyPath: $0.primaryKey.keyPath]))
            }
    }
}

extension SQL {
    public struct Delete<From: SQL.Table, Returning> {
        var isEmpty: Bool
        var `where`: [ISO.`9075`.Fragment] = []
        var returning: [ISO.`9075`.Fragment] = []
    }
}

extension SQL.Delete {
    public func returning<R>(fragments: [ISO.`9075`.Fragment]) -> SQL.Delete<From, R> {
        SQL.Delete<From, R>(isEmpty: isEmpty, where: `where`, returning: fragments)
    }

    public func `where`(
        _ keyPath: KeyPath<From.TableColumns, some SQL.Query.Expression<some _OptionalPromotable<Bool?>>>
    ) -> Self {
        var update = self
        update.where.append(From.columns[keyPath: keyPath].queryFragment)
        return update
    }

    @_disfavoredOverload
    public func `where`(
        _ predicate: (From.TableColumns) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> Self {
        var update = self
        update.where.append(predicate(From.columns).queryFragment)
        return update
    }

    public func `where`(
        @SQL.Query.Builder<Bool> _ predicate: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self {
        var update = self
        update.where.append(contentsOf: predicate(From.columns))
        return update
    }
}

extension SQL {
    public typealias DeleteOf<From: SQL.Table> = SQL.Delete<From, ()>
}

extension SQL.Delete: SQL.Statement {
    public typealias QueryValue = Returning

    public var query: ISO.`9075`.Fragment {
        guard !isEmpty else { return "" }
        var query: ISO.`9075`.Fragment = "DELETE FROM "
        if let schemaName = From.schemaName {
            query.append("\(quote: schemaName).")
        }
        query.append("\(quote: From.tableName)")
        if let tableAlias = From.tableAlias {
            query.append(" AS \(quote: tableAlias)")
        }
        if !`where`.isEmpty {
            let `where`: ISO.`9075`.Fragment = `where`.map { "(\($0))" }.joined(separator: " AND ")
            query.append("\(.newline)WHERE \(`where`)")
        }
        if !returning.isEmpty {
            query.append("\(.newline)RETURNING \(returning.joined(separator: ", "))")
        }
        return query
    }
}

extension SQL.Delete {
    public func returning<QueryValue: SQL.Query.Representable>(
        _ selection: (From.TableColumns) -> SQL.Columns.Stored<From, QueryValue>
    ) -> SQL.Delete<From, QueryValue> {
        returning(fragments: [selection(From.columns).returning])
    }

    @_disfavoredOverload
    public func returning<each QueryValue: SQL.Query.Representable>(
        _ selection: (From.TableColumns) -> (repeat SQL.Columns.Stored<From, each QueryValue>)
    ) -> SQL.Delete<From, (repeat each QueryValue)> {
        let columns = selection(From.columns)
        var fragments: [ISO.`9075`.Fragment] = []
        for column in repeat each columns {
            fragments.append(column.returning)
        }
        return returning(fragments: fragments)
    }

    @_disfavoredOverload
    public func returning<each Value: SQL.Query.Expression>(
        _ selection: (From.TableColumns) -> (repeat each Value)
    ) -> SQL.Delete<From, (repeat (each Value).QueryValue)>
    where repeat (each Value).QueryValue: SQL.Query.Representable {
        returning(
            fragments: $_isSelecting.withValue(true) {
                let values = selection(From.columns)
                var fragments: [ISO.`9075`.Fragment] = []
                for value in repeat each values {
                    fragments.append(value.queryFragment)
                }
                return fragments
            }
        )
    }

    public func returning(_ selection: (From.TableColumns) -> From.TableColumns) -> SQL.Delete<From, From> {
        returning(fragments: From.TableColumns.all.map(\.returning))
    }
}
