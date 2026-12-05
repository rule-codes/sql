public import Byte
public import IETF_RFC_4122
public import Time

extension SQL.Query {
    /// A decoder may be non-escapable: one that reads a row its connection lends cannot outlive that row.
    public protocol Decoder: ~Escapable {
        mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]?

        mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double?

        mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64?

        mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64?

        mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String?

        mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool?

        mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant?

        mutating func decode(_ columnType: IETF.RFC.`4122`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`4122`.UUID?

        mutating func decode<T: SQL.Query.Representable>(_ columnType: T.Type) throws(SQL.Query.Decoding.Error) -> T.QueryOutput?

        mutating func decode<Column: _TableColumnExpression>(
            _ column: Column
        ) throws(SQL.Query.Decoding.Error) -> Column.Value.QueryOutput?
    }
}

extension SQL.Query.Decoder where Self: ~Escapable {
    @inlinable
    @inline(__always)
    public mutating func decode<T: SQL.Query.Representable>(
        _ columnType: T.Type
    ) throws(SQL.Query.Decoding.Error) -> T.QueryOutput? {
        try T?(decoder: &self)?.queryOutput
    }

    @inlinable
    @inline(__always)
    public mutating func decode<each T: SQL.Query.Representable>(
        columns columnTypes: (repeat each T).Type
    ) throws(SQL.Query.Decoding.Error) -> (repeat (each T).QueryOutput) {
        try (repeat (each T)(decoder: &self).queryOutput)
    }

    @available(*, deprecated, renamed: "decode(columns:)")
    public mutating func decodeColumns<each T: SQL.Query.Representable>(
        _ columnTypes: (repeat each T).Type
    ) throws(SQL.Query.Decoding.Error) -> (repeat (each T).QueryOutput) {
        try decode(columns: columnTypes)
    }

    @inlinable
    @inline(__always)
    public mutating func decode<Column: _TableColumnExpression>(
        _ column: Column
    ) throws(SQL.Query.Decoding.Error) -> Column.Value.QueryOutput? {
        try Column.Value?(decoder: &self)?.queryOutput
    }

    @_disfavoredOverload
    @inlinable
    @inline(__always)
    public mutating func decode<Column: _TableColumnExpression, Value>(
        _ column: Column
    ) throws(SQL.Query.Decoding.Error) -> Value.QueryOutput?
    where Column.Value == Value? {
        // WHY: `?? nil` makes the call pick the other overload; without it, this one calls itself.
        // swiftlint:disable:next redundant_nil_coalescing
        try decode(column) ?? nil
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Decoder")
    public typealias QueryDecoder = SQL.Query.Decoder
}
