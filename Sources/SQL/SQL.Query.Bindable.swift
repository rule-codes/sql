public import Byte
public import Cardinal
public import IETF_RFC_9562
public import ISO_9075_2
public import Time

extension SQL.Query {
    public protocol Bindable: SQL.Query.Representable, SQL.Query.Expression where QueryValue: SQL.Query.Bindable {
        associatedtype QueryValue = Self

        var parameter: ISO.`9075`.`2`.Value { get }
    }
}

extension SQL.Query.Bindable {
    public var fragment: ISO.`9075`.`2`.Fragment { "\(parameter)" }
}

extension [Byte]: SQL.Query.Bindable, SQL.Query.Expression {
    public var parameter: ISO.`9075`.`2`.Value { .blob(self) }
}

extension Bool: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .bool(self) }
}

extension Double: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .double(self) }
}

extension Float: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .double(Double(self)) }
}

extension Int: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(Int64(self)) }
}

extension Int8: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(Int64(self)) }
}

extension Int16: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(Int64(self)) }
}

extension Int32: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(Int64(self)) }
}

extension Int64: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(self) }
}

extension String: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .text(self) }
}

extension UInt8: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(Int64(self)) }
}

extension UInt16: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(Int64(self)) }
}

extension UInt32: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .int(Int64(self)) }
}

extension UInt64: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value {
        Int64(exactly: self).map(ISO.`9075`.`2`.Value.int) ?? .invalid(ISO.`9075`.`2`.Value.Failure("\(self) exceeds the largest SQL integer"))
    }
}

extension Cardinal: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { UInt64(UInt(self)).parameter }
}

extension Time.Instant: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .timestamp(self) }
}

extension IETF.RFC.`9562`.UUID: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { .uuid(self) }
}

extension SQL.Query.Bindable where Self: LosslessStringConvertible {
    public var parameter: ISO.`9075`.`2`.Value { description.parameter }
}

extension SQL.Query.Bindable where Self: RawRepresentable, RawValue: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value { rawValue.parameter }
}
