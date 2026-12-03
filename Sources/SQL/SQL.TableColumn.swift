public import ISO_9075_Foundation

public protocol _TableColumnExpression<Root, Value>: SQL.QueryExpression where Value == QueryValue {
    associatedtype Root: SQL.Table
    associatedtype Value: SQL.QueryRepresentable

    var _names: [String] { get }

    var defaultValue: Value.QueryOutput? { get }

    var keyPath: KeyPath<Root, Value.QueryOutput> { get }
}

extension SQL.TableColumnExpression {
    public var _names: [String] { [name] }

    public var returningFragment: ISO.`9075`.Fragment {
        Value.queryFragment(decoding: "\(quote: name)")
    }
}

extension SQL {
    public struct TableColumn<Root: SQL.Table, Value: SQL.QueryRepresentable & SQL.QueryBindable>:
        SQL.WritableTableColumnExpression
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

extension SQL.TableColumn {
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
    ) -> SQL.TableColumn<Root, Value>
    where Value: SQL.QueryBindable {
        SQL.TableColumn(name, keyPath: keyPath(), default: defaultValue())
    }

    @inlinable
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value>,
        default defaultValue: @autoclosure @escaping () -> Value? = nil
    ) -> SQL.TableColumn<Root, Value>
    where Value: SQL.QueryBindable, Value == Value.QueryOutput {
        SQL.TableColumn(name, keyPath: keyPath(), default: defaultValue())
    }

    @_disfavoredOverload
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.ColumnGroup<Root, Value>
    where Value: SQL.Table, Value.QueryOutput: SQL.Table {
        SQL.ColumnGroup(name, keyPath: keyPath(), default: defaultValue())
    }

    @_disfavoredOverload
    public static func `for`(
        _ name: String,
        keyPath: KeyPath<Root, Value>,
        default defaultValue: Value? = nil
    ) -> SQL.ColumnGroup<Root, Value>
    where Value: SQL.Table, Value == Value.QueryOutput {
        SQL.ColumnGroup(name, keyPath: keyPath, default: defaultValue)
    }

    public static func `for`<Wrapped>(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>,
        default defaultValue: @autoclosure @escaping () -> Value.QueryOutput? = nil
    ) -> SQL.OptionalColumnGroup<Root, Wrapped>
    where Value == Wrapped?, Wrapped: SQL.Table, Wrapped.QueryOutput: SQL.Table {
        SQL.OptionalColumnGroup(base: SQL.ColumnGroup(name, keyPath: keyPath(), default: defaultValue()))
    }
}

extension SQL.GeneratedColumn {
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
