public import Cardinal
public import ISO_9075_Call_Level_Interface

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == (), Base.Joins == (), Base.From.QueryOutput == Base.From {
    public func all<Value>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        as loading: some SQL.Loading<Base.From, Value>
    ) throws(ISO.`9075`.Error) -> [Value] {
        try loading.values(of: all(connection), from: base.select(), connection)
    }

    public func one<Value>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        as loading: some SQL.Loading<Base.From, Value>
    ) throws(ISO.`9075`.Error) -> Value? {
        try SQL.Fetching<SQL.SelectOf<Base.From>>(base.select().limit(1)).all(connection, as: loading).first
    }

    public func page<Value>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        limit: Cardinal,
        as loading: some SQL.Loading<Base.From, Value>
    ) throws(ISO.`9075`.Error) -> SQL.Page<Value> {
        let page = try page(connection, limit: limit)
        let shown = base.select().limit(Swift.Int(clamping: limit))
        return SQL.Page(rows: try loading.values(of: page.rows, from: shown, connection), more: page.more)
    }
}
