public import Byte
public import ISO_9075_Foundation
public import IETF_RFC_4122
public import Time

extension SQL.Query {
    public protocol Bindable: SQL.Query.Representable, SQL.Query.Expression where QueryValue: SQL.Query.Bindable {
        associatedtype QueryValue = Self

        // swift-linter:disable:next compound identifier
        // REASON: one family with `queryFragment`, which keeps its `query` word (see SQL.Query.Expression); a bare `binding` would split the family.
        var queryBinding: ISO.`9075`.Value { get }
    }
}

extension SQL.Query.Bindable {
    public var queryFragment: ISO.`9075`.Fragment { "\(queryBinding)" }
}

extension [Byte]: SQL.Query.Bindable, SQL.Query.Expression {
    public var queryBinding: ISO.`9075`.Value { .blob(self) }
}

extension Bool: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .bool(self) }
}

extension Double: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .double(self) }
}

extension Float: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .double(Double(self)) }
}

extension Int: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int8: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int16: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int32: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension Int64: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(self) }
}

extension String: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .text(self) }
}

extension UInt8: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension UInt16: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension UInt32: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .int(Int64(self)) }
}

extension UInt64: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value {
        Int64(exactly: self).map(ISO.`9075`.Value.int) ?? .invalid(ISO.`9075`.Value.Failure("\(self) exceeds the largest SQL integer"))
    }
}

extension Time.Instant: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .timestamp(self) }
}

extension IETF.RFC.`4122`.UUID: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value { .uuid(self) }
}

extension SQL.Query.Bindable where Self: LosslessStringConvertible {
    // swift-linter:disable:next compound identifier
    // REASON: one family with `queryFragment`, which keeps its `query` word (see SQL.Query.Expression); a bare `binding` would split the family.
    public var queryBinding: ISO.`9075`.Value { description.queryBinding }
}

extension SQL.Query.Bindable where Self: RawRepresentable, RawValue: SQL.Query.Bindable {
    // swift-linter:disable:next compound identifier
    // REASON: one family with `queryFragment`, which keeps its `query` word (see SQL.Query.Expression); a bare `binding` would split the family.
    public var queryBinding: ISO.`9075`.Value { rawValue.queryBinding }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Bindable")
    public typealias QueryBindable = SQL.Query.Bindable
}
