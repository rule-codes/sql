public import Byte
public import ISO_9075_Foundation
public import RFC_4122
public import Time

extension SQL {
    public protocol QueryBindable: SQL.QueryRepresentable, SQL.QueryExpression where QueryValue: SQL.QueryBindable {
        associatedtype QueryValue = Self

        var queryBinding: ISO.`9075`.Value { get }
    }
}

extension SQL.QueryBindable {
    public var queryFragment: ISO.`9075`.Fragment { "\(queryBinding)" }
}

extension [Byte]: SQL.QueryBindable, SQL.QueryExpression {
    public var queryBinding: ISO.`9075`.Value { .blob(self) }
}

extension Bool: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .bool(self) }
}

extension Double: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .double(self) }
}

extension Float: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .double(Double(self)) }
}

extension Int: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int8: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int16: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int32: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int64: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(self) }
}

extension String: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .text(self) }
}

extension UInt8: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension UInt16: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension UInt32: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension UInt64: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value {
        Int64(exactly: self).map(ISO.`9075`.Value.int) ?? .invalid(ISO.`9075`.Value.Failure("\(self) exceeds the largest SQL integer"))
    }
}

extension Time.Instant: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .timestamp(self) }
}

extension IETF.RFC.`4122`.UUID: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { .uuid(self) }
}

extension SQL.QueryBindable where Self: LosslessStringConvertible {
    public var queryBinding: ISO.`9075`.Value { description.queryBinding }
}

extension SQL.QueryBindable where Self: RawRepresentable, RawValue: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value { rawValue.queryBinding }
}
