public import ISO_9075_Foundation

public protocol _TableColumnExpression<Root, Value>: SQL.Query.Expression where Value == QueryValue {
    associatedtype Root: SQL.Table
    associatedtype Value: SQL.Query.Representable

    var _names: [String] { get }

    var defaultValue: Value.QueryOutput? { get }

    var keyPath: KeyPath<Root, Value.QueryOutput> { get }
}

extension SQL.Columns.Expression {
    public var _names: [String] { [name] }

    public var returning: ISO.`9075`.Fragment {
        Value.queryFragment(decoding: "\(quote: name)")
    }

    @available(*, deprecated, renamed: "returning")
    public var returningFragment: ISO.`9075`.Fragment {
        returning
    }
}

extension SQL.Columns {
    public struct Stored<Root: SQL.Table, Value: SQL.Query.Representable & SQL.Query.Bindable>:
        SQL.Columns.Writable
    {
        public let name: String

        @usableFromInline
        let _defaultValue: () -> Value.QueryOutput?

        @usableFromInline
        let _keyPath: () -> KeyPath<Root, Value.QueryOutput>

        @inlinable
        public init(
            _ name: String,
            keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>,
            default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
        ) {
            self.name = name
            self._defaultValue = defaultValue
            self._keyPath = keyPath
        }

        @inlinable
        public init(
            _ name: String,
            keyPath: @autoclosure @escaping () -> KeyPath<Root, Value>,
            default defaultValue: @autoclosure @escaping () -> Value? = nil
        ) where Value == Value.QueryOutput {
            self.name = name
            self._defaultValue = defaultValue
            self._keyPath = keyPath
        }
    }
}

extension SQL.Columns.Stored {
    public typealias QueryValue = Value

    public var defaultValue: Value.QueryOutput? { _defaultValue() }

    public var keyPath: KeyPath<Root, Value.QueryOutput> { _keyPath() }

    public var queryFragment: ISO.`9075`.Fragment {
        let column: ISO.`9075`.Fragment = "\(Root.self).\(quote: name)"
        return _isSelecting ? Value.queryFragment(decoding: column) : column
    }

    public var _columns: [SQL.Column<Root>] {
        [SQL.Column(name: name, isWritable: true, keyPath: keyPath, as: Value.self)]
    }

    public var _writableColumns: [SQL.Column<Root>] { _columns }
}

extension _TableColumn {
    @inlinable
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.Columns.Stored<Root, Value>
    where Value: SQL.Query.Bindable {
        SQL.Columns.Stored(name, keyPath: keyPath(), default: defaultValue())
    }

    @inlinable
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value>,
        default defaultValue: @autoclosure @escaping () -> Value? = nil
    ) -> SQL.Columns.Stored<Root, Value>
    where Value: SQL.Query.Bindable, Value == Value.QueryOutput {
        SQL.Columns.Stored(name, keyPath: keyPath(), default: defaultValue())
    }

    @_disfavoredOverload
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.Columns.Group<Root, Value>
    where Value: SQL.Table, Value.QueryOutput: SQL.Table {
        SQL.Columns.Group(name, keyPath: keyPath(), default: defaultValue())
    }

    @_disfavoredOverload
    public static func `for`(
        _ name: String,
        keyPath: KeyPath<Root, Value>,
        default defaultValue: Value? = nil
    ) -> SQL.Columns.Group<Root, Value>
    where Value: SQL.Table, Value == Value.QueryOutput {
        SQL.Columns.Group(name, keyPath: keyPath, default: defaultValue)
    }

    public static func `for`<Wrapped>(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.Columns.Nullable<Root, Wrapped>
    where Value == Wrapped?, Wrapped: SQL.Table, Wrapped.QueryOutput: SQL.Table {
        SQL.Columns.Nullable(base: SQL.Columns.Group(name, keyPath: keyPath(), default: defaultValue()))
    }
}

extension SQL.Columns.Generated {
    public typealias QueryValue = Value

    public var defaultValue: Value.QueryOutput? { _defaultValue() }

    public var keyPath: KeyPath<Root, Value.QueryOutput> { _keyPath() }

    public var queryFragment: ISO.`9075`.Fragment {
        let column: ISO.`9075`.Fragment = "\(Root.self).\(quote: name)"
        return _isSelecting ? Value.queryFragment(decoding: column) : column
    }

    public var _columns: [SQL.Column<Root>] {
        [SQL.Column(name: name, isWritable: false, keyPath: keyPath, as: Value.self)]
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Stored")
    public typealias TableColumn<Root: SQL.Table, Value: SQL.Query.Representable & SQL.Query.Bindable> = SQL.Columns.Stored<Root, Value>
}
