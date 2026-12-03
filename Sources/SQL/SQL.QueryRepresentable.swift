public import Byte
public import ISO_9075_Foundation
public import RFC_4122
public import Time

extension SQL {
    public protocol QueryRepresentable<QueryOutput>: SQL.QueryDecodable {
        associatedtype QueryOutput

        init(queryOutput: QueryOutput)

        var queryOutput: QueryOutput { get }

        static func queryFragment(decoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment

        static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment

        static func _queryFragment(jsonDecoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment

        static var _valuesColumns: [SQL.ValuesElement.Column] { get }

        static var _valuesFieldOffsets: [Int] { get }

        static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Int?

    }
}

extension SQL.QueryRepresentable {
    public static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        queryFragment
    }

    public static func _queryFragment(jsonDecoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        queryFragment
    }

    @inlinable
    @inline(__always)
    public static func queryFragment(decoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        queryFragment
    }

}

extension SQL.QueryRepresentable where Self: SQL.QueryDecodable, Self == QueryOutput {
    @inlinable
    @inline(__always)
    public init(queryOutput: QueryOutput) {
        self = queryOutput
    }

    @inlinable
    @inline(__always)
    public var queryOutput: QueryOutput {
        self
    }
}

extension [Byte]: SQL.QueryRepresentable {}

extension Bool: SQL.QueryRepresentable {
    public static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        "\(ISO.`9075`.Keyword.jsonBooleanOpen)\(queryFragment)\(ISO.`9075`.Keyword.jsonBooleanClose)"
    }
}

extension Double: SQL.QueryRepresentable {}

extension Float: SQL.QueryRepresentable {}

extension Int: SQL.QueryRepresentable {}

extension Int8: SQL.QueryRepresentable {}

extension Int16: SQL.QueryRepresentable {}

extension Int32: SQL.QueryRepresentable {}

extension Int64: SQL.QueryRepresentable {}

extension String: SQL.QueryRepresentable {}

extension UInt8: SQL.QueryRepresentable {}

extension UInt16: SQL.QueryRepresentable {}

extension UInt32: SQL.QueryRepresentable {}

extension UInt64: SQL.QueryRepresentable {}

extension Time.Instant: SQL.QueryRepresentable {}

extension IETF.RFC.`4122`.UUID: SQL.QueryRepresentable {}
