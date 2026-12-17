public import Byte
public import IETF_RFC_4122
public import ISO_9075
public import Time

extension SQL.Query {
    public protocol Decoder: ~Escapable {
        mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]?

        mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double?

        mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64?

        mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64?

        mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String?

        mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool?

        mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant?

        mutating func decode(_ columnType: IETF.RFC.`4122`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`4122`.UUID?

        mutating func decode(_ columnType: ISO.`9075`.Value.Type) throws(SQL.Query.Decoding.Error) -> ISO.`9075`.Value?

        mutating func decode<T: SQL.Query.Representable>(_ columnType: T.Type) throws(SQL.Query.Decoding.Error) -> T.QueryOutput?

        mutating func decode<Column: _TableColumnExpression>(
            _ column: Column
        ) throws(SQL.Query.Decoding.Error) -> Column.Value.QueryOutput?
    }
}

extension SQL.Query.Decoder where Self: ~Escapable {
    @inlinable
    public mutating func decode(_ columnType: ISO.`9075`.Value.Type) throws(SQL.Query.Decoding.Error) -> ISO.`9075`.Value? {
        try decode(String.self).map(ISO.`9075`.Value.text)
    }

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
        // swiftlint:disable:next redundant_nil_coalescing
        try decode(column) ?? nil
    }
}
