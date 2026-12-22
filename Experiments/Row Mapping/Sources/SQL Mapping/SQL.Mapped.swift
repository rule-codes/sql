import Optic
public import SQL

extension SQL {
    public protocol Mapped<Value>: SQL.Table {
        associatedtype Value
        static var body: SQL.Mapping<Self, Value> { get }
    }
}

extension SQL.Mapped {
    public init(_ value: Value) { self = Self.body.partial.backward(value) }

    public func value() throws(SQL.Unreadable) -> Value { try Self.body.partial.forward(self) }
}

extension SQL.Mapped {
    public typealias Field = SQL.Mapping<Self, Value>.Field
}
