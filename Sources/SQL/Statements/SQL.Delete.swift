// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_2

extension SQL.Table {
    public static func delete() -> SQL.DeleteOf<Self> {
        SQL.Where().delete()
    }
}

extension SQL.Keyed.Table {
    public static func delete(_ row: Self) -> SQL.DeleteOf<Self> {
        delete()
            .where {
                $0.primaryKey.eq(PrimaryKey(output: row[keyPath: $0.primaryKey.keyPath]))
            }
    }
}

extension SQL {
    public struct Delete<From: SQL.Table, Returning> {
        var isEmpty: Bool
        var `where`: [ISO.`9075`.`2`.Fragment]
        var returning: [ISO.`9075`.`2`.Fragment] = []
    }
}

extension SQL.Delete {
    public func returning<R>(fragments: [ISO.`9075`.`2`.Fragment]) -> SQL.Delete<From, R> {
        SQL.Delete<From, R>(isEmpty: isEmpty, where: `where`, returning: fragments)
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
    public typealias DeleteOf<From: SQL.Table> = SQL.Delete<From, ()>
}

extension SQL.Delete: SQL.Statement {
    public typealias QueryValue = Returning

    public var query: ISO.`9075`.`2`.Fragment {
        guard !isEmpty else { return "" }
        var query: ISO.`9075`.`2`.Fragment = "DELETE FROM "
        if let schema = From.primary.schema {
            query.append("\(quote: schema).")
        }
        query.append("\(quote: From.primary.name)")
        if let correlation = From.primary.correlation {
            query.append(" AS \(quote: correlation)")
        }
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

extension SQL.Delete {
    public func returning<QueryValue: SQL.Query.Representable>(
        _ selection: (From.Definition) -> SQL.Columns.Stored<From, QueryValue>
    ) -> SQL.Delete<From, QueryValue> {
        returning(fragments: [selection(From.columns).returning])
    }

    @_disfavoredOverload
    public func returning<each QueryValue: SQL.Query.Representable>(
        _ selection: (From.Definition) -> (repeat SQL.Columns.Stored<From, each QueryValue>)
    ) -> SQL.Delete<From, (repeat each QueryValue)> {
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
    ) -> SQL.Delete<From, (repeat (each Value).QueryValue)>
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

    public func returning(_ selection: (From.Definition) -> From.Definition) -> SQL.Delete<From, From> {
        returning(fragments: From.Definition.all.map(\.returning))
    }
}
