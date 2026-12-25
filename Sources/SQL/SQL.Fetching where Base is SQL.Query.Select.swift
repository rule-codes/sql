public import Cardinal
public import ISO_9075_3

extension SQL.Fetching where Base: SQL.Query.Select {
    public func page<First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        unique order: (Base.From.Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput)?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<Base.From.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput)>
    where Base.QueryValue == (), Base.Joins == () {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            let terms = [_PageTerm] { order(Base.From.columns) }
            let condition = terms.condition(after: last, as: (First, repeat each Value).self)
            let query = try base.select().paged(by: terms, from: condition).selecting(terms).limited(to: limit)
            let rows = try connection.fetchAll(query) { decoder throws(SQL.Query.Decoding.Error) in
                (row: try Base.From(decoder: &decoder).output, start: try decoder.decode(columns: (First, repeat each Value).self))
            }
            return SQL.Paged(reading: rows, limit: limit)
        }
    }
}

extension SQL.Fetching {
    public func page<Row: SQL.Query.Representable, From: SQL.Table, each Join: SQL.Table, First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        unique order: (From.Definition, repeat (each Join).Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput)?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<Row.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput)>
    where Base == SQL.Select<Row, From, (repeat each Join)> {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try page(connection, by: [_PageTerm] { order(From.columns, repeat (each Join).columns) }, after: last, as: (First, repeat each Value).self, limit: limit)
        }
    }

    // WHEN TO REMOVE: When the form above accepts a statement of one join that a function returned; Swift 6.4 takes its pack for a tuple.
    public func page<Row: SQL.Query.Representable, From: SQL.Table, Join: SQL.Table, First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        unique order: (From.Definition, Join.Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput)?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<Row.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput)>
    where Base == SQL.Select<Row, From, Join> {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try page(connection, by: [_PageTerm] { order(From.columns, Join.columns) }, after: last, as: (First, repeat each Value).self, limit: limit)
        }
    }

    private func page<Row: SQL.Query.Representable, From: SQL.Table, Joins, First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        by terms: [_PageTerm],
        after last: (First.QueryOutput, repeat (each Value).QueryOutput)?,
        as values: (First, repeat each Value).Type,
        limit: Cardinal
    ) throws(ISO.`9075`.`3`.Error) -> SQL.Paged<Row.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput)>
    where Base == SQL.Select<Row, From, Joins> {
        let query = try base.paged(by: terms, from: terms.condition(after: last, as: values)).selecting(terms).limited(to: limit)
        let rows = try connection.fetchAll(query) { decoder throws(SQL.Query.Decoding.Error) in
            (row: try Row(decoder: &decoder).output, start: try decoder.decode(columns: values))
        }
        return SQL.Paged(reading: rows, limit: limit)
    }
}
