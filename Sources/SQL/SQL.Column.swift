public import ISO_9075_Foundation

extension SQL {
    public struct Column<Root: SQL.Table> {
        public let name: String
        public let isWritable: Bool
        package let render: (Root) -> ISO.`9075`.Fragment
        package let isNull: (Root) -> Bool
        package let decoding: @Sendable (ISO.`9075`.Fragment) -> ISO.`9075`.Fragment
        public let jsonEncoding: @Sendable (ISO.`9075`.Fragment) -> ISO.`9075`.Fragment
        public let keyPath: PartialKeyPath<Root>?

        package init(
            name: String,
            isWritable: Bool,
            render: @escaping (Root) -> ISO.`9075`.Fragment,
            isNull: @escaping (Root) -> Bool,
            decoding: @escaping @Sendable (ISO.`9075`.Fragment) -> ISO.`9075`.Fragment,
            jsonEncoding: @escaping @Sendable (ISO.`9075`.Fragment) -> ISO.`9075`.Fragment,
            keyPath: PartialKeyPath<Root>?
        ) {
            self.name = name
            self.isWritable = isWritable
            self.render = render
            self.isNull = isNull
            self.decoding = decoding
            self.jsonEncoding = jsonEncoding
            self.keyPath = keyPath
        }

        package init<Value: SQL.Query.Representable & SQL.Query.Bindable>(
            name: String,
            isWritable: Bool,
            keyPath: KeyPath<Root, Value.QueryOutput>,
            as _: Value.Type
        ) {
            self.init(
                name: name,
                isWritable: isWritable,
                render: { Value(queryOutput: $0[keyPath: keyPath]).queryFragment },
                isNull: { Value(queryOutput: $0[keyPath: keyPath]).queryBinding == .null },
                decoding: { Value.queryFragment(decoding: $0) },
                jsonEncoding: { Value._queryFragment(jsonEncoding: $0) },
                keyPath: keyPath
            )
        }
    }
}

extension SQL.Column {
    public var queryFragment: ISO.`9075`.Fragment {
        let column: ISO.`9075`.Fragment = "\(Root.self).\(quote: name)"
        return _isSelecting ? decoding(column) : column
    }

    public var returning: ISO.`9075`.Fragment {
        decoding("\(quote: name)")
    }

    @available(*, deprecated, renamed: "returning")
    public var returningFragment: ISO.`9075`.Fragment {
        returning
    }

    var fieldOffset: Int? {
        keyPath.flatMap { MemoryLayout<Root>.offset(of: $0) }
    }

    public func aliased<Name: SQL.Alias>(_: Name.Type) -> SQL.Column<SQL.Aliased<Root, Name>> {
        SQL.Column<SQL.Aliased<Root, Name>>(
            name: name,
            isWritable: isWritable,
            render: { [render] alias in render(alias.base) },
            isNull: { [isNull] alias in isNull(alias.base) },
            decoding: decoding,
            jsonEncoding: jsonEncoding,
            keyPath: keyPath.flatMap { (\SQL.Aliased<Root, Name>.base as PartialKeyPath).appending(path: $0) }
        )
    }

    public var optional: SQL.Column<Root?> {
        SQL.Column<Root?>(
            name: name,
            isWritable: isWritable,
            render: { [render] root in root.map(render) ?? "NULL" },
            isNull: { [isNull] root in root.map(isNull) ?? true },
            decoding: decoding,
            jsonEncoding: jsonEncoding,
            keyPath: nil
        )
    }

    package func rooted<Outer: SQL.Table>(at path: KeyPath<Outer, Root>) -> SQL.Column<Outer> {
        SQL.Column<Outer>(
            name: name,
            isWritable: isWritable,
            render: { [render] outer in render(outer[keyPath: path]) },
            isNull: { [isNull] outer in isNull(outer[keyPath: path]) },
            decoding: decoding,
            jsonEncoding: jsonEncoding,
            keyPath: keyPath.flatMap { (path as PartialKeyPath).appending(path: $0) }
        )
    }

    package func rendering(_ root: Root, primaryKeys: Set<String>) -> ISO.`9075`.Fragment {
        primaryKeys.contains(name) && isNull(root) ? "\(ISO.`9075`.Keyword.defaultPrimaryKey)" : render(root)
    }
}
