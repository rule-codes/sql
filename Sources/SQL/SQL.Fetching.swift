public import Cardinal
public import ISO_9075_3
internal import Order

extension SQL {
    public struct Fetching<Base, Failure: SQL.Failure> {
        public let base: Base

        @inlinable
        public init(_ base: Base) {
            self.base = base
        }
    }
}

extension SQL.Fetching where Base: SQL.Statement, Base.QueryValue: SQL.Query.Representable {
    @inlinable
    public func all(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Failure) -> [Base.QueryValue.QueryOutput] {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
                try Base.QueryValue(decoder: &decoder).output
            }
        }
    }

    @inlinable
    public func all(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(Failure) -> [Base.QueryValue.QueryOutput] {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
                try Base.QueryValue(decoder: &decoder).output
            }
        }
    }

    @inlinable
    public func one(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Failure) -> Base.QueryValue.QueryOutput? {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchOne(base.query) { decoder throws(SQL.Query.Decoding.Error) in
                try Base.QueryValue(decoder: &decoder).output
            }
        }
    }
}

extension SQL.Fetching where Base: SQL.Statement {
    @inlinable
    public func all<each Value: SQL.Query.Representable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Failure) -> [(repeat (each Value).QueryOutput)] where Base.QueryValue == (repeat each Value) {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (repeat each Value).self)
            }
        }
    }

    @inlinable
    public func all<each Value: SQL.Query.Representable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(Failure) -> [(repeat (each Value).QueryOutput)] where Base.QueryValue == (repeat each Value) {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (repeat each Value).self)
            }
        }
    }

    @inlinable
    public func one<each Value: SQL.Query.Representable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Failure) -> (repeat (each Value).QueryOutput)? where Base.QueryValue == (repeat each Value) {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchOne(base.query) { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (repeat each Value).self)
            }
        }
    }
}

extension SQL.Fetching where Base: SQL.Query.Partial {
    @inlinable
    public func exists(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Failure) -> Bool {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try SQL.Expression<Bool>("SELECT \(base.exists())").fetch.one(connection) ?? false
        }
    }
}

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == (), Base.Joins == () {
    @inlinable
    public func count(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Failure) -> Cardinal {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            let rows = try base.select().count().fetch.one(connection) ?? 0
            do throws(Cardinal.Error) {
                return try Cardinal(rows)
            } catch {
                throw .decoding("a row count of \(rows) is no cardinal: \(error)")
            }
        }
    }

    @inlinable
    public func all(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Failure) -> [Base.From.QueryOutput] {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
                try Base.From(decoder: &decoder).output
            }
        }
    }

    @inlinable
    public func all(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(Failure) -> [Base.From.QueryOutput] {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
                try Base.From(decoder: &decoder).output
            }
        }
    }

    @inlinable
    public func one(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Failure) -> Base.From.QueryOutput? {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchOne(base.select().limit(1).query) { decoder throws(SQL.Query.Decoding.Error) in
                try Base.From(decoder: &decoder).output
            }
        }
    }
}

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == () {
    @inlinable
    public func all<each Join: SQL.Table>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Failure) -> [(Base.From.QueryOutput, repeat (each Join).QueryOutput)]
    where Base.Joins == (repeat each Join) {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (Base.From, repeat each Join).self)
            }
        }
    }

    @inlinable
    public func all<each Join: SQL.Table>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(Failure) -> [(Base.From.QueryOutput, repeat (each Join).QueryOutput)]
    where Base.Joins == (repeat each Join) {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (Base.From, repeat each Join).self)
            }
        }
    }

    @inlinable
    public func one<each Join: SQL.Table>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(Failure) -> (Base.From.QueryOutput, repeat (each Join).QueryOutput)?
    where Base.Joins == (repeat each Join) {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try connection.fetchOne(base.select().limit(1).query) { decoder throws(SQL.Query.Decoding.Error) in
                try decoder.decode(columns: (Base.From, repeat each Join).self)
            }
        }
    }
}

extension SQL.Fetching: Swift.Sendable where Base: Swift.Sendable {}
extension SQL.Fetching: Swift.Equatable where Base: Swift.Equatable {}
extension SQL.Fetching: Swift.Hashable where Base: Swift.Hashable {}

extension SQL.Fetching {
    public func page<From>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        after last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<From.QueryOutput, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From> {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try keyed(connection, select: { $0 }, .ascending, from: last, limit: limit)
        }
    }

    public func page<From, Selection: SQL.Query.Expression>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        select selection: (From.Definition) -> Selection,
        after last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<Selection.QueryValue.QueryOutput, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From>, Selection.QueryValue: SQL.Query.Representable {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try keyed(connection, select: selection, .ascending, from: last, limit: limit)
        }
    }

    public func page<From, Loaded>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        after last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal,
        as loading: some SQL.Loading<From, Loaded>
    ) throws(Failure) -> SQL.Paged<Loaded, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From>, From.QueryOutput == From {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try keyed(connection, .ascending, from: last, limit: limit, as: loading)
        }
    }

    public func page<From>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        before last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<From.QueryOutput, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From> {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try keyed(connection, select: { $0 }, .descending, from: last, limit: limit)
        }
    }

    public func page<From, Selection: SQL.Query.Expression>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        select selection: (From.Definition) -> Selection,
        before last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<Selection.QueryValue.QueryOutput, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From>, Selection.QueryValue: SQL.Query.Representable {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try keyed(connection, select: selection, .descending, from: last, limit: limit)
        }
    }

    public func page<From, Loaded>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        before last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal,
        as loading: some SQL.Loading<From, Loaded>
    ) throws(Failure) -> SQL.Paged<Loaded, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From>, From.QueryOutput == From {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            try keyed(connection, .descending, from: last, limit: limit, as: loading)
        }
    }

    private func keyed<From, Selection: SQL.Query.Expression>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        select selection: (From.Definition) -> Selection,
        _ direction: Order.Direction,
        from last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal
    ) throws(ISO.`9075`.`3`.Error) -> SQL.Paged<Selection.QueryValue.QueryOutput, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From>, Selection.QueryValue: SQL.Query.Representable {
        let terms = [_PageTerm](key: From.self, direction)
        let condition = last.flatMap { terms.condition(after: From.PrimaryKey(output: $0)._allFragments) }
        let query = try base.select(selection).paged(by: terms, from: condition).selecting(terms).limited(to: limit)
        let rows = try connection.fetchAll(query) { decoder throws(SQL.Query.Decoding.Error) in
            (row: try Selection.QueryValue(decoder: &decoder).output, start: try From.PrimaryKey(decoder: &decoder).output)
        }
        return SQL.Paged(reading: rows, limit: limit)
    }

    private func keyed<From, Loaded>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        _ direction: Order.Direction,
        from last: From.PrimaryKey.QueryOutput?,
        limit: Cardinal,
        as loading: some SQL.Loading<From, Loaded>
    ) throws(ISO.`9075`.`3`.Error) -> SQL.Paged<Loaded, From.PrimaryKey.QueryOutput>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From>, From.QueryOutput == From {
        let page = try keyed(connection, select: { $0 }, direction, from: last, limit: limit)
        let terms = [_PageTerm](key: From.self, direction)
        let condition = last.flatMap { terms.condition(after: From.PrimaryKey(output: $0)._allFragments) }
        let shown = try base.select().paged(by: terms, from: condition).limit(Swift.Int(clamping: limit))
        return SQL.Paged(rows: try loading.values(of: page.rows, from: shown, connection), next: page.next)
    }

    public func page<From, First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        by order: (From.Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput, From.PrimaryKey.QueryOutput)?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<From.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput, From.PrimaryKey.QueryOutput)>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From> {
        try page(connection, select: { $0 }, by: order, after: last, limit: limit)
    }

    public func page<From, Selection: SQL.Query.Expression, First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        select selection: (From.Definition) -> Selection,
        by order: (From.Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput, From.PrimaryKey.QueryOutput)?,
        limit: Cardinal
    ) throws(Failure) -> SQL.Paged<Selection.QueryValue.QueryOutput, (First.QueryOutput, repeat (each Value).QueryOutput, From.PrimaryKey.QueryOutput)>
    where
        Base == SQL.Where<From>,
        From: SQL.Keyed.Table,
        From.DefaultScope == SQL.Where<From>,
        Selection.QueryValue: SQL.Query.Representable
    {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            let ordered = [_PageTerm] { order(From.columns) }
            let terms = ordered + [_PageTerm](key: From.self, ordered.last?.direction ?? .ascending)
            let condition = terms.condition(after: last, as: (First, repeat each Value, From.PrimaryKey).self)
            let query = try base.select(selection).paged(by: terms, from: condition).selecting(terms).limited(to: limit)
            let rows = try connection.fetchAll(query) { decoder throws(SQL.Query.Decoding.Error) in
                (
                    row: try Selection.QueryValue(decoder: &decoder).output,
                    start: try decoder.decode(columns: (First, repeat each Value, From.PrimaryKey).self)
                )
            }
            return SQL.Paged(reading: rows, limit: limit)
        }
    }

    public func page<From, Loaded, First: SQL.Query.Bindable, each Value: SQL.Query.Bindable>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        by order: (From.Definition) -> (_OrderingTerm<First>, repeat _OrderingTerm<each Value>),
        after last: (First.QueryOutput, repeat (each Value).QueryOutput, From.PrimaryKey.QueryOutput)?,
        limit: Cardinal,
        as loading: some SQL.Loading<From, Loaded>
    ) throws(Failure) -> SQL.Paged<Loaded, (First.QueryOutput, repeat (each Value).QueryOutput, From.PrimaryKey.QueryOutput)>
    where Base == SQL.Where<From>, From: SQL.Keyed.Table, From.DefaultScope == SQL.Where<From>, From.QueryOutput == From {
        let page = try page(connection, by: order, after: last, limit: limit)
        return try Failure.database { () throws(ISO.`9075`.`3`.Error) in
            let ordered = [_PageTerm] { order(From.columns) }
            let terms = ordered + [_PageTerm](key: From.self, ordered.last?.direction ?? .ascending)
            let condition = terms.condition(after: last, as: (First, repeat each Value, From.PrimaryKey).self)
            let shown = try base.select().paged(by: terms, from: condition).limit(Swift.Int(clamping: limit))
            return SQL.Paged(rows: try loading.values(of: page.rows, from: shown, connection), next: page.next)
        }
    }

}
