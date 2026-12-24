public import Byte
public import Cardinal
public import IETF_RFC_9562
public import Time

extension SQL.Query {
    public protocol Decodable: _OptionalPromotable, SendableMetatype {
        init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error)
    }
}

extension [Byte]: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let result = try decoder.decode([Byte].self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Double: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let result = try decoder.decode(Double.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Int64: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let result = try decoder.decode(Int64.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension String: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let result = try decoder.decode(String.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Bool: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self = try Int(decoder: &decoder) != 0
    }
}

extension Cardinal: SQL.Query.Decodable, SendableMetatype {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try Int64(decoder: &decoder)
        guard let count = UInt(exactly: n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(count)
    }
}

extension Time.Instant: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let result = try decoder.decode(Time.Instant.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension Float: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        try self.init(Double(decoder: &decoder))
    }
}

extension Int: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int.min)...Int64(Int.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension Int8: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int8.min)...Int64(Int8.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension Int16: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int16.min)...Int64(Int16.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension Int32: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try Int64(decoder: &decoder)
        guard (Int64(Int32.min)...Int64(Int32.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try UInt64(decoder: &decoder)
        guard let value = Self(exactly: n) else { throw .overflow("\(n) as \(Self.self)") }
        self = value
    }
}

extension UInt8: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try UInt64(decoder: &decoder)
        guard (UInt64(UInt8.min)...UInt64(UInt8.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt16: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try UInt64(decoder: &decoder)
        guard (UInt64(UInt16.min)...UInt64(UInt16.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt32: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let n = try UInt64(decoder: &decoder)
        guard (UInt64(UInt32.min)...UInt64(UInt32.max)).contains(n) else { throw .overflow("\(n) as \(Self.self)") }
        self.init(n)
    }
}

extension UInt64: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let result = try decoder.decode(UInt64.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension IETF.RFC.`9562`.UUID: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        guard let result = try decoder.decode(IETF.RFC.`9562`.UUID.self)
        else { throw .missingRequiredColumn }
        self = result
    }
}

extension SQL.Query.Decodable where Self: LosslessStringConvertible {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let string = try String(decoder: &decoder)
        guard let losslessStringConvertible = Self(string)
        else {
            throw .dataCorrupted("\(string) as \(Self.self)")
        }
        self = losslessStringConvertible
    }
}

extension SQL.Query.Decodable where Self: RawRepresentable, RawValue: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        let rawValue = try RawValue(decoder: &decoder)
        guard let rawRepresentable = Self(rawValue: rawValue)
        else {
            throw .dataCorrupted("\(rawValue) as \(Self.self)")
        }
        self = rawRepresentable
    }
}
