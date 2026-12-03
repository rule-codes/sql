public import Byte
public import RFC_4122
public import Time

extension SQL {
    /// A decoder may be non-escapable: one that reads a row its connection lends cannot outlive that row.
    public protocol QueryDecoder: ~Escapable {
        mutating func decode(_ columnType: [Byte].Type) throws(SQL.QueryDecodingError) -> [Byte]?

        mutating func decode(_ columnType: Double.Type) throws(SQL.QueryDecodingError) -> Double?

        mutating func decode(_ columnType: Int64.Type) throws(SQL.QueryDecodingError) -> Int64?

        mutating func decode(_ columnType: UInt64.Type) throws(SQL.QueryDecodingError) -> UInt64?

        mutating func decode(_ columnType: String.Type) throws(SQL.QueryDecodingError) -> String?

        mutating func decode(_ columnType: Bool.Type) throws(SQL.QueryDecodingError) -> Bool?

        mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.QueryDecodingError) -> Time.Instant?

        mutating func decode(_ columnType: IETF.RFC.`4122`.UUID.Type) throws(SQL.QueryDecodingError) -> IETF.RFC.`4122`.UUID?

        mutating func decode<T: SQL.QueryRepresentable>(_ columnType: T.Type) throws(SQL.QueryDecodingError) -> T.QueryOutput?

        mutating func decode<Column: _TableColumnExpression>(
            _ column: Column
        ) throws(SQL.QueryDecodingError) -> Column.Value.QueryOutput?
    }
}

extension SQL.QueryDecoder where Self: ~Escapable {
    @inlinable
    @inline(__always)
    public mutating func decode<T: SQL.QueryRepresentable>(
        _ columnType: T.Type
    ) throws(SQL.QueryDecodingError) -> T.QueryOutput? {
        try T?(decoder: &self)?.queryOutput
    }

    @inlinable
    @inline(__always)
    public mutating func decodeColumns<each T: SQL.QueryRepresentable>(
        _ columnTypes: (repeat each T).Type
    ) throws(SQL.QueryDecodingError) -> (repeat (each T).QueryOutput) {
        try (repeat (each T)(decoder: &self).queryOutput)
    }

    @inlinable
    @inline(__always)
    public mutating func decode<Column: _TableColumnExpression>(
        _ column: Column
    ) throws(SQL.QueryDecodingError) -> Column.Value.QueryOutput? {
        try Column.Value?(decoder: &self)?.queryOutput
    }

    @_disfavoredOverload
    @inlinable
    @inline(__always)
    public mutating func decode<Column: _TableColumnExpression, Value>(
        _ column: Column
    ) throws(SQL.QueryDecodingError) -> Value.QueryOutput?
    where Column.Value == Value? {
        // WHY: `?? nil` makes the call pick the other overload; without it, this one calls itself.
        // swiftlint:disable:next redundant_nil_coalescing
        try decode(column) ?? nil
    }
}
