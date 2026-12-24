import Cardinal
public import ISO_9075_2

extension SQL {
    @dynamicMemberLookup
    public protocol Table: SQL.Query.Representable, SQL.Query.Partial, _SelectSource {
        associatedtype QueryValue = Self

        associatedtype From = Never

        associatedtype Draft = Never

        associatedtype Definition: SQL.Definition<Self>

        associatedtype Selection: SQL.Selection<Self>

        associatedtype DefaultScope: SQL.Query.Select<(), Self, ()>

        static var columns: Definition { get }

        static var primary: SQL.Primary { get }

        static var all: DefaultScope { get }
    }
}

extension SQL.Table {
    public static var unscoped: SQL.Where<Self> {
        SQL.Where(scope: .unscoped)
    }

    @_disfavoredOverload
    public static var none: SQL.Where<Self> {
        SQL.Where(scope: .empty)
    }

    static var _allColumnsFragment: ISO.`9075`.`2`.Fragment {
        columns.fragment
    }

    public static subscript<Member: _TableColumnExpression>(
        dynamicMember keyPath: KeyPath<Definition, Member>
    ) -> Member {
        columns[keyPath: keyPath]
    }

    public var query: ISO.`9075`.`2`.Fragment {
        "SELECT \(Definition.all.map { "\($0.render(self)) AS \(quote: $0.name)" }.joined(separator: ", "))"
    }

    public var fragment: ISO.`9075`.`2`.Fragment {
        _allFragments.joined(separator: ", ")
    }

    public var _allFragments: [ISO.`9075`.`2`.Fragment] {
        Definition.all.map { $0.render(self) }
    }
}

extension SQL.Table where DefaultScope == SQL.Where<Self> {
    public static var all: DefaultScope {
        SQL.Where()
    }
}

extension SQL.Table {
    @inlinable
    public static var fetch: SQL.Fetching<DefaultScope> { all.fetch }
}

extension SQL.Table {
    public static func newest(
        @SQL.Query.Builder<()> per partition: (Definition) -> [ISO.`9075`.`2`.Fragment],
        @SQL.Query.Builder<()> by order: (Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> SQL.SelectOf<Self> {
        SQL.Where<Self>().newest(per: partition, by: order)
    }
}
