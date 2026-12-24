public import Byte
public import IETF_RFC_9562
public import ISO_9075_2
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

        mutating func decode(_ columnType: IETF.RFC.`9562`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`9562`.UUID?

        mutating func decode(_ columnType: ISO.`9075`.`2`.Value.Type) throws(SQL.Query.Decoding.Error) -> ISO.`9075`.`2`.Value?

        mutating func decode<T: SQL.Query.Representable>(_ columnType: T.Type) throws(SQL.Query.Decoding.Error) -> T.QueryOutput?

        mutating func decode<Column: _TableColumnExpression>(
            _ column: Column
        ) throws(SQL.Query.Decoding.Error) -> Column.Value.QueryOutput?
    }
}

extension SQL.Query.Decoder where Self: ~Escapable {
    @inlinable
    public mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64? {
        try decode(Int64.self).map { value throws(SQL.Query.Decoding.Error) in
            guard let unsigned = UInt64(exactly: value) else { throw .overflow("\(value) as UInt64") }
            return unsigned
        }
    }

    @inlinable
    public mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool? {
        try decode(Int64.self).map { $0 != 0 }
    }

    @inlinable
    public mutating func decode(_ columnType: ISO.`9075`.`2`.Value.Type) throws(SQL.Query.Decoding.Error) -> ISO.`9075`.`2`.Value? {
        try decode(String.self).map(ISO.`9075`.`2`.Value.text)
    }

    @inlinable
    @inline(__always)
    public mutating func decode<T: SQL.Query.Representable>(
        _ columnType: T.Type
    ) throws(SQL.Query.Decoding.Error) -> T.QueryOutput? {
        try T?(decoder: &self)?.output
    }

    @inlinable
    @inline(__always)
    public mutating func decode<each T: SQL.Query.Representable>(
        columns columnTypes: (repeat each T).Type
    ) throws(SQL.Query.Decoding.Error) -> (repeat (each T).QueryOutput) {
        try (repeat (each T)(decoder: &self).output)
    }

    @inlinable
    @inline(__always)
    public mutating func decode<Column: _TableColumnExpression>(
        _ column: Column
    ) throws(SQL.Query.Decoding.Error) -> Column.Value.QueryOutput? {
        try Column.Value?(decoder: &self)?.output
    }

    @_disfavoredOverload
    @inlinable
    @inline(__always)
    public mutating func decode<Column: _TableColumnExpression, Value>(
        _ column: Column
    ) throws(SQL.Query.Decoding.Error) -> Value.QueryOutput?
    where Column.Value == Value? {
        let value: Column.Value.QueryOutput? = try decode(column)
        return value.flatMap { $0 }
    }
}
