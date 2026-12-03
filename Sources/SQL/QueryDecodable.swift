public import Byte
public import RFC_4122
public import Time

extension SQL {
    public protocol QueryDecodable: _OptionalPromotable, SendableMetatype {
        init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError)
    }
}

extension [Byte]: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        guard let result = try decoder.decode([Byte].self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Double: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        guard let result = try decoder.decode(Double.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Int64: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        guard let result = try decoder.decode(Int64.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension String: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        guard let result = try decoder.decode(String.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Bool: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        self = try Int(decoder: &decoder) != 0
    }
}

extension Time.Instant: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        guard let result = try decoder.decode(Time.Instant.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Float: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        try self.init(Double(decoder: &decoder))
    }
}

extension Int: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int.min)...Int64(Int.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension Int8: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int8.min)...Int64(Int8.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension Int16: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int16.min)...Int64(Int16.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension Int32: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int32.min)...Int64(Int32.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try UInt64(decoder: &decoder)
        guard let value = Self(exactly: n) else { throw .overflow("\(n) as \(Self.self)") }
        self = value
    }
}

extension UInt8: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try UInt64(decoder: &decoder)
        guard (UInt64(UInt8.min)...UInt64(UInt8.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt16: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try UInt64(decoder: &decoder)
        guard (UInt64(UInt16.min)...UInt64(UInt16.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt32: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let n = try UInt64(decoder: &decoder)
        guard (UInt64(UInt32.min)...UInt64(UInt32.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt64: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        guard let result = try decoder.decode(UInt64.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension IETF.RFC.`4122`.UUID: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        guard let result = try decoder.decode(IETF.RFC.`4122`.UUID.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension SQL.QueryDecodable where Self: LosslessStringConvertible {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let string = try String(decoder: &decoder)
        guard let losslessStringConvertible = Self(string)
        else {
            throw .dataCorrupted("\(string) as \(Self.self)")
        }
        self = losslessStringConvertible
    }
}

extension SQL.QueryDecodable where Self: RawRepresentable, RawValue: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        let rawValue = try RawValue(decoder: &decoder)
        guard let rawRepresentable = Self(rawValue: rawValue)
        else {
            throw .dataCorrupted("\(rawValue) as \(Self.self)")
        }
        self = rawRepresentable
    }
}
