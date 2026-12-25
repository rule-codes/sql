public import ISO_9075_3

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == (), Base.Joins == (), Base.From.QueryOutput == Base.From {
    public func all<Value>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        as loading: some SQL.Loading<Base.From, Value>
    ) throws(Failure) -> [Value] {
        let rows = try all(connection)
        return try Failure.database { () throws(ISO.`9075`.`3`.Error) in try loading.values(of: rows, from: base.select(), connection) }
    }

    public func one<Value>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        as loading: some SQL.Loading<Base.From, Value>
    ) throws(Failure) -> Value? {
        try SQL.Fetching<SQL.SelectOf<Base.From>, Failure>(base.select().limit(1)).all(connection, as: loading).first
    }
}
