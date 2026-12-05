public import Byte
public import ISO_9075_Foundation
public import IETF_RFC_4122
public import Time

extension SQL.Query {
    public protocol Representable<QueryOutput>: SQL.Query.Decodable {
        associatedtype QueryOutput

        init(queryOutput: QueryOutput)

        // swift-linter:disable:next compound identifier
        // REASON: every table, table-columns and selection type has this member beside the members @Table makes from the column names; the `query` word keeps it apart from a column named `fragment` or `output`.
        var queryOutput: QueryOutput { get }

        // swift-linter:disable:next compound identifier
        // REASON: every table, table-columns and selection type has this member beside the members @Table makes from the column names; the `query` word keeps it apart from a column named `fragment` or `output`.
        static func queryFragment(decoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment

        static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment

        static func _queryFragment(jsonDecoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment

        static var _valuesColumns: [SQL.Layout.Column] { get }

        static var _valuesFieldOffsets: [Int] { get }

        static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Int?

    }
}

extension SQL.Query.Representable {
    public static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        queryFragment
    }

    public static func _queryFragment(jsonDecoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        queryFragment
    }

    @inlinable
    @inline(__always)
    // swift-linter:disable:next compound identifier
    // REASON: every table, table-columns and selection type has this member beside the members @Table makes from the column names; the `query` word keeps it apart from a column named `fragment` or `output`.
    public static func queryFragment(decoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        queryFragment
    }

}

extension SQL.Query.Representable where Self: SQL.Query.Decodable, Self == QueryOutput {
    @inlinable
    @inline(__always)
    public init(queryOutput: QueryOutput) {
        self = queryOutput
    }

    @inlinable
    @inline(__always)
    // swift-linter:disable:next compound identifier
    // REASON: every table, table-columns and selection type has this member beside the members @Table makes from the column names; the `query` word keeps it apart from a column named `fragment` or `output`.
    public var queryOutput: QueryOutput {
        self
    }
}

extension [Byte]: SQL.Query.Representable {}

extension Bool: SQL.Query.Representable {
    public static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        "\(ISO.`9075`.Keyword.jsonBooleanOpen)\(queryFragment)\(ISO.`9075`.Keyword.jsonBooleanClose)"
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

extension Time.Instant: SQL.Query.Representable {}

extension IETF.RFC.`4122`.UUID: SQL.Query.Representable {}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Representable")
    public typealias QueryRepresentable = SQL.Query.Representable
}
