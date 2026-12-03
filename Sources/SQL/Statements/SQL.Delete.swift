// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_Foundation

extension SQL.Table {
    public static func delete() -> SQL.DeleteOf<Self> {
        SQL.Where().delete()
    }
}

extension SQL.PrimaryKeyedTable {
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
            query.append("\(.newlineOrSpace)WHERE \(`where`)")
        }
        if !returning.isEmpty {
            query.append("\(.newlineOrSpace)RETURNING \(returning.joined(separator: ", "))")
        }
        return query
    }
}
