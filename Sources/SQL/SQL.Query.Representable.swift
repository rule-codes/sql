public import Byte
public import Cardinal
public import IETF_RFC_9562
public import ISO_9075_2
public import Ordinal
public import Time

extension SQL.Query {
    public protocol Representable<QueryOutput>: SQL.Query.Decodable {
        associatedtype QueryOutput

        init(output: QueryOutput)

        var output: QueryOutput { get }

        static func fragment(decoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment

        static func _queryFragment(jsonEncoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment

        static func _queryFragment(jsonDecoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment

        static var _valuesColumns: [SQL.Layout.Column] { get }

        static var _valuesFieldOffsets: [Int] { get }

        static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Ordinal?

    }
}

extension SQL.Query.Representable {
    public static func _queryFragment(jsonEncoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        fragment
    }

    public static func _queryFragment(jsonDecoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        fragment
    }

    @inlinable
    @inline(__always)
    public static func fragment(decoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        fragment
    }

}

extension SQL.Query.Representable where Self: SQL.Query.Decodable, Self == QueryOutput {
    @inlinable
    @inline(__always)
    public init(output: QueryOutput) {
        self = output
    }

    @inlinable
    @inline(__always)
    public var output: QueryOutput {
        self
    }
}

extension [Byte]: SQL.Query.Representable {}

extension Bool: SQL.Query.Representable {
    public static func _queryFragment(jsonEncoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        "\(ISO.`9075`.`2`.Keyword.jsonBooleanOpen)\(fragment)\(ISO.`9075`.`2`.Keyword.jsonBooleanClose)"
    }
}

extension Double: SQL.Query.Representable {}

extension Float: SQL.Query.Representable {}

extension Int: SQL.Query.Representable {}

extension Int8: SQL.Query.Representable {}

extension Int16: SQL.Query.Representable {}

extension Int32: SQL.Query.Representable {}

extension Int64: SQL.Query.Representable {}

extension String: SQL.Query.Representable {}

extension UInt8: SQL.Query.Representable {}

extension UInt16: SQL.Query.Representable {}

extension UInt32: SQL.Query.Representable {}

extension UInt64: SQL.Query.Representable {}

extension Cardinal: SQL.Query.Representable {}

extension Time.Instant: SQL.Query.Representable {}

extension IETF.RFC.`9562`.UUID: SQL.Query.Representable {}
