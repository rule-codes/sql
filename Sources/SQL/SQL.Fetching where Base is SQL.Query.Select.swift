public import Cardinal
public import ISO_9075_Call_Level_Interface

extension SQL.Fetching where Base: SQL.Query.Select {
    public func page<First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        unique order: (Base.From.Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput)?,
        limit: Cardinal
    ) throws(ISO.`9075`.Error) -> SQL.Paged<Base.From.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput)>
    where Base.QueryValue == (), Base.Joins == () {
        let terms = [_PageTerm] { order(Base.From.columns) }
        let condition = terms.condition(after: last, as: (First, repeat each Value).self)
        let query = try base.select().paged(by: terms, from: condition).selecting(terms).limited(to: limit)
        let rows = try connection.fetchAll(query) { decoder throws(SQL.Query.Decoding.Error) in
            (row: try Base.From(decoder: &decoder).output, start: try decoder.decode(columns: (First, repeat each Value).self))
        }
        return SQL.Paged(reading: rows, limit: limit)
    }
}

extension SQL.Fetching {
    public func page<Row: SQL.Query.Representable, From: SQL.Table, each Join: SQL.Table, First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        unique order: (From.Definition, repeat (each Join).Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput)?,
        limit: Cardinal
    ) throws(ISO.`9075`.Error) -> SQL.Paged<Row.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput)>
    where Base == SQL.Select<Row, From, (repeat each Join)> {
        let terms = [_PageTerm] { order(From.columns, repeat (each Join).columns) }
        let condition = terms.condition(after: last, as: (First, repeat each Value).self)
        let query = try base.paged(by: terms, from: condition).selecting(terms).limited(to: limit)
        let rows = try connection.fetchAll(query) { decoder throws(SQL.Query.Decoding.Error) in
            (row: try Row(decoder: &decoder).output, start: try decoder.decode(columns: (First, repeat each Value).self))
        }
        return SQL.Paged(reading: rows, limit: limit)
    }
}
