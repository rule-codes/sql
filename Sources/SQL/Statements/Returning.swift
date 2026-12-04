// swift-format-ignore-file: AmbiguousTrailingClosureOverload

import ISO_9075_Foundation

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

    public func returning(_ selection: (From.TableColumns) -> From.TableColumns) -> SQL.Delete<From, From> {
        returning(fragments: From.TableColumns.all.map(\.returning))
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

    public func returning(_ selection: (Into.TableColumns) -> Into.TableColumns) -> SQL.Insert<Into, Into> {
        returning(fragments: Into.TableColumns.all.map(\.returning))
    }
}

extension SQL.Update {
    public func returning<QueryValue: SQL.Query.Representable>(
        _ selection: (From.TableColumns) -> SQL.Columns.Stored<From, QueryValue>
    ) -> SQL.Update<From, QueryValue> {
        returning(fragments: [selection(From.columns).returning])
    }

    @_disfavoredOverload
    public func returning<each QueryValue: SQL.Query.Representable>(
        _ selection: (From.TableColumns) -> (repeat SQL.Columns.Stored<From, each QueryValue>)
    ) -> SQL.Update<From, (repeat each QueryValue)> {
        let columns = selection(From.columns)
        var fragments: [ISO.`9075`.Fragment] = []
        for column in repeat each columns {
            fragments.append(column.returning)
        }
        return returning(fragments: fragments)
    }

    public func returning(_ selection: (From.TableColumns) -> From.TableColumns) -> SQL.Update<From, From> {
        returning(fragments: From.TableColumns.all.map(\.returning))
    }
}
