public import Cardinal
public import ISO_9075_Call_Level_Interface

extension SQL {
    public struct Fetching<Base> {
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
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> [Base.QueryValue.QueryOutput] {
        try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.QueryValue(decoder: &decoder).output
        }
    }

    @inlinable
    public func all(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(ISO.`9075`.Error) -> [Base.QueryValue.QueryOutput] {
        try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.QueryValue(decoder: &decoder).output
        }
    }

    @inlinable
    public func page(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        limit: Cardinal
    ) throws(ISO.`9075`.Error) -> SQL.Page<Base.QueryValue.QueryOutput> {
        let rows = try connection.fetchAll(base.query(maximum: limit)) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.QueryValue(decoder: &decoder).output
        }
        return SQL.Page(reading: rows, limit: limit)
    }

    @inlinable
    public func one(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> Base.QueryValue.QueryOutput? {
        try connection.fetchOne(base.query) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.QueryValue(decoder: &decoder).output
        }
    }
}

extension SQL.Fetching where Base: SQL.Statement {
    @inlinable
    public func all<each Value: SQL.Query.Representable>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> [(repeat (each Value).QueryOutput)] where Base.QueryValue == (repeat each Value) {
        try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
            try decoder.decode(columns: (repeat each Value).self)
        }
    }

    @inlinable
    public func all<each Value: SQL.Query.Representable>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(ISO.`9075`.Error) -> [(repeat (each Value).QueryOutput)] where Base.QueryValue == (repeat each Value) {
        try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
            try decoder.decode(columns: (repeat each Value).self)
        }
    }

    @inlinable
    public func one<each Value: SQL.Query.Representable>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> (repeat (each Value).QueryOutput)? where Base.QueryValue == (repeat each Value) {
        try connection.fetchOne(base.query) { decoder throws(SQL.Query.Decoding.Error) in
            try decoder.decode(columns: (repeat each Value).self)
        }
    }
}

extension SQL.Fetching where Base: SQL.Query.Partial {
    @inlinable
    public func exists(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> Bool {
        try SQL.Expression<Bool>("SELECT \(base.exists())").fetch.one(connection) ?? false
    }
}

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == (), Base.Joins == () {
    @inlinable
    public func count(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> Cardinal {
        let rows = try base.select().count().fetch.one(connection) ?? 0
        do throws(Cardinal.Error) {
            return try Cardinal(rows)
        } catch {
            throw .decoding("a row count of \(rows) is no cardinal: \(error)")
        }
    }

    @inlinable
    public func all(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> [Base.From.QueryOutput] {
        try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.From(decoder: &decoder).output
        }
    }

    @inlinable
    public func all(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(ISO.`9075`.Error) -> [Base.From.QueryOutput] {
        try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.From(decoder: &decoder).output
        }
    }

    @inlinable
    public func page(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        limit: Cardinal
    ) throws(ISO.`9075`.Error) -> SQL.Page<Base.From.QueryOutput> {
        let rows = try connection.fetchAll(base.query(maximum: limit)) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.From(decoder: &decoder).output
        }
        return SQL.Page(reading: rows, limit: limit)
    }

    @inlinable
    public func one(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> Base.From.QueryOutput? {
        try connection.fetchOne(base.select().limit(1).query) { decoder throws(SQL.Query.Decoding.Error) in
            try Base.From(decoder: &decoder).output
        }
    }
}

extension SQL.Fetching where Base: SQL.Query.Select, Base.QueryValue == () {
    @inlinable
    public func all<each Join: SQL.Table>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> [(Base.From.QueryOutput, repeat (each Join).QueryOutput)]
    where Base.Joins == (repeat each Join) {
        try connection.fetchAll(base.query) { decoder throws(SQL.Query.Decoding.Error) in
            try decoder.decode(columns: (Base.From, repeat each Join).self)
        }
    }

    @inlinable
    public func all<each Join: SQL.Table>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable,
        maximum bound: Cardinal
    ) throws(ISO.`9075`.Error) -> [(Base.From.QueryOutput, repeat (each Join).QueryOutput)]
    where Base.Joins == (repeat each Join) {
        try connection.fetchAll(base.query(maximum: bound), maximum: bound) { decoder throws(SQL.Query.Decoding.Error) in
            try decoder.decode(columns: (Base.From, repeat each Join).self)
        }
    }

    @inlinable
    public func one<each Join: SQL.Table>(
        _ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.Error) -> (Base.From.QueryOutput, repeat (each Join).QueryOutput)?
    where Base.Joins == (repeat each Join) {
        try connection.fetchOne(base.select().limit(1).query) { decoder throws(SQL.Query.Decoding.Error) in
            try decoder.decode(columns: (Base.From, repeat each Join).self)
        }
    }
}

extension SQL.Fetching: Swift.Sendable where Base: Swift.Sendable {}
extension SQL.Fetching: Swift.Equatable where Base: Swift.Equatable {}
extension SQL.Fetching: Swift.Hashable where Base: Swift.Hashable {}
