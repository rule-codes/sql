public import ISO_9075_2
import Product_Macro

extension SQL {
    @Memberwise
    public struct Column<Root: SQL.Table> {
        public let name: String
        public let isWritable: Bool
        let value: (Root) -> (any SQL.Query.Bindable)?
        let type: any SQL.Query.Bindable.Type
        public let keyPath: PartialKeyPath<Root>?

        package init<Value: SQL.Query.Representable & SQL.Query.Bindable>(
            name: String,
            isWritable: Bool,
            keyPath: KeyPath<Root, Value.QueryOutput>,
            as _: Value.Type
        ) {
            self.init(
                name: name,
                isWritable: isWritable,
                value: { Value(output: $0[keyPath: keyPath]) },
                type: Value.self,
                keyPath: keyPath
            )
        }
    }
}

extension SQL.Column {
    public var fragment: ISO.`9075`.`2`.Fragment {
        let column: ISO.`9075`.`2`.Fragment = "\(Root.self).\(quote: name)"
        return _isSelecting ? decoding(column) : column
    }

    public var returning: ISO.`9075`.`2`.Fragment {
        decoding("\(quote: name)")
    }

    public var jsonEncoding: @Sendable (ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        { [type] in type._queryFragment(jsonEncoding: $0) }
    }

    package func render(_ root: Root) -> ISO.`9075`.`2`.Fragment {
        value(root)?.fragment ?? "NULL"
    }

    package func isNull(_ root: Root) -> Bool {
        value(root).map { $0.parameter == .null } ?? true
    }

    func decoding(_ fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        type.fragment(decoding: fragment)
    }

    var fieldOffset: Int? {
        keyPath.flatMap { MemoryLayout<Root>.offset(of: $0) }
    }

    public func aliased<Name: SQL.Alias>(_: Name.Type) -> SQL.Column<SQL.Aliased<Root, Name>> {
        SQL.Column<SQL.Aliased<Root, Name>>(
            name: name,
            isWritable: isWritable,
            value: { [value] alias in value(alias.base) },
            type: type,
            keyPath: keyPath.flatMap { (\SQL.Aliased<Root, Name>.base as PartialKeyPath).appending(path: $0) }
        )
    }

    public var optional: SQL.Column<Root?> {
        SQL.Column<Root?>(
            name: name,
            isWritable: isWritable,
            value: { [value] root in root.flatMap(value) },
            type: type,
            keyPath: nil
        )
    }

    package func rooted<Outer: SQL.Table>(at path: KeyPath<Outer, Root>) -> SQL.Column<Outer> {
        SQL.Column<Outer>(
            name: name,
            isWritable: isWritable,
            value: { [value] outer in value(outer[keyPath: path]) },
            type: type,
            keyPath: keyPath.flatMap { (path as PartialKeyPath).appending(path: $0) }
        )
    }

    package func rendering(_ root: Root, primaryKeys: Set<String>) -> ISO.`9075`.`2`.Fragment {
        primaryKeys.contains(name) && isNull(root) ? "\(ISO.`9075`.`2`.Keyword.defaultPrimaryKey)" : render(root)
    }
}
