public import ISO_9075_2

extension SQL.Columns.Expression {
    public var _names: [String] { [name] }

    public var returning: ISO.`9075`.`2`.Fragment {
        Value.fragment(decoding: "\(quote: name)")
    }
}

extension SQL.Columns {
    public struct Stored<Root: SQL.Table, Value: SQL.Query.Representable & SQL.Query.Bindable>:
        SQL.Columns.Writable
    {
        public let name: String

        @usableFromInline
        let _keyPath: () -> KeyPath<Root, Value.QueryOutput>

        @inlinable
        public init(
            _ name: String,
            keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>
        ) {
            self.name = name
            self._keyPath = keyPath
        }

        @inlinable
        public init(
            _ name: String,
            keyPath: @autoclosure @escaping () -> KeyPath<Root, Value>
        ) where Value == Value.QueryOutput {
            self.name = name
            self._keyPath = keyPath
        }
    }
}

extension SQL.Columns.Stored {
    public typealias QueryValue = Value

    public var keyPath: KeyPath<Root, Value.QueryOutput> { _keyPath() }

    public var fragment: ISO.`9075`.`2`.Fragment {
        let column: ISO.`9075`.`2`.Fragment = "\(Root.self).\(quote: name)"
        return _isSelecting ? Value.fragment(decoding: column) : column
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
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>
    ) -> SQL.Columns.Stored<Root, Value>
    where Value: SQL.Query.Bindable {
        SQL.Columns.Stored(name, keyPath: keyPath())
    }

    @inlinable
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value>
    ) -> SQL.Columns.Stored<Root, Value>
    where Value: SQL.Query.Bindable, Value == Value.QueryOutput {
        SQL.Columns.Stored(name, keyPath: keyPath())
    }

    @_disfavoredOverload
    public static func `for`(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>
    ) -> SQL.Columns.Group<Root, Value>
    where Value: SQL.Table, Value.QueryOutput: SQL.Table {
        SQL.Columns.Group(name, keyPath: keyPath())
    }

    @_disfavoredOverload
    public static func `for`(
        _ name: String,
        keyPath: KeyPath<Root, Value>
    ) -> SQL.Columns.Group<Root, Value>
    where Value: SQL.Table, Value == Value.QueryOutput {
        SQL.Columns.Group(name, keyPath: keyPath)
    }

    public static func `for`<Wrapped>(
        _ name: String,
        keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>
    ) -> SQL.Columns.Nullable<Root, Wrapped>
    where Value == Wrapped?, Wrapped: SQL.Table, Wrapped.QueryOutput: SQL.Table {
        SQL.Columns.Nullable(base: SQL.Columns.Group(name, keyPath: keyPath()))
    }
}

extension SQL.Columns.Generated {
    public typealias QueryValue = Value

    public var keyPath: KeyPath<Root, Value.QueryOutput> { _keyPath() }

    public var fragment: ISO.`9075`.`2`.Fragment {
        let column: ISO.`9075`.`2`.Fragment = "\(Root.self).\(quote: name)"
        return _isSelecting ? Value.fragment(decoding: column) : column
    }

    public var _columns: [SQL.Column<Root>] {
        [SQL.Column(name: name, isWritable: false, keyPath: keyPath, as: Value.self)]
    }
}
