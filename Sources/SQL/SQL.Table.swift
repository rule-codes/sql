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
        var query = ISO.`9075`.`2`.Fragment()
        query.append(sql: "SELECT ")
        let columns = Definition.all
        for index in columns.indices {
            if index > 0 { query.append(sql: ", ") }
            query.append(columns[index].render(self))
            query.append(alias: columns[index].name)
        }
        return query
    }

    public var fragment: ISO.`9075`.`2`.Fragment {
        ISO.`9075`.`2`.Fragment(listing: Definition.all) { $0.render(self) }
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
    public static var fetch: SQL.Fetching<DefaultScope, ISO.`9075`.`3`.Error> { all.fetch }
}

extension SQL.Table {
    public static func newest(
        @SQL.Query.Builder<()> per partition: (Definition) -> [ISO.`9075`.`2`.Fragment],
        @SQL.Query.Builder<()> by order: (Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> SQL.SelectOf<Self> {
        SQL.Where<Self>().newest(per: partition, by: order)
    }
}

#if hasFeature(Embedded)
    extension SQL.Table {
        subscript<Values, Member>(
            at values: KeyPath<Self, Values>,
            column column: KeyPath<Values, Member>
        ) -> Member {
            self[keyPath: values][keyPath: column]
        }

        subscript<Values>(
            at values: KeyPath<Self, Values>,
            column column: PartialKeyPath<Values>
        ) -> Any {
            self[keyPath: values][keyPath: column]
        }
    }
#endif
