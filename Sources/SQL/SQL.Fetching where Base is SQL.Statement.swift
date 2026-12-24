public import ISO_9075_3

extension SQL.Fetching where Base: SQL.Statement, Base.QueryValue: SQL.Query.Representable {
    @inlinable
    public func each<Thrown: Swift::Error>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        body: (Base.QueryValue.QueryOutput) throws(Thrown) -> ISO.`9075`.`3`.Iteration
    ) throws(ISO.`9075`.`3`.Failure<Thrown>) {
        try connection.fetchEach(
            base.query,
            decoding: { decoder throws(SQL.Query.Decoding.Error) in
                try Base.QueryValue(decoder: &decoder).output
            },
            body: body
        )
    }
}

extension SQL.Fetching where Base: SQL.Statement {
    @inlinable
    public func each<each Value: SQL.Query.Representable, Thrown: Swift::Error>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        body: ((repeat (each Value).QueryOutput)) throws(Thrown) -> ISO.`9075`.`3`.Iteration
    ) throws(ISO.`9075`.`3`.Failure<Thrown>) where Base.QueryValue == (repeat each Value) {
        try connection.fetchEach(
            base.query,
            decoding: { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (repeat each Value).self)
            },
            body: body
        )
    }
}

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == (), Base.Joins == () {
    @inlinable
    public func each<Thrown: Swift::Error>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        body: (Base.From.QueryOutput) throws(Thrown) -> ISO.`9075`.`3`.Iteration
    ) throws(ISO.`9075`.`3`.Failure<Thrown>) {
        try connection.fetchEach(
            base.query,
            decoding: { decoder throws(SQL.Query.Decoding.Error) in
                try Base.From(decoder: &decoder).output
            },
            body: body
        )
    }
}

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == () {
    @inlinable
    public func each<each Join: SQL.Table, Thrown: Swift::Error>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        body: ((Base.From.QueryOutput, repeat (each Join).QueryOutput)) throws(Thrown) -> ISO.`9075`.`3`.Iteration
    ) throws(ISO.`9075`.`3`.Failure<Thrown>) where Base.Joins == (repeat each Join) {
        try connection.fetchEach(
            base.query,
            decoding: { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (Base.From, repeat each Join).self)
            },
            body: body
        )
    }
}
