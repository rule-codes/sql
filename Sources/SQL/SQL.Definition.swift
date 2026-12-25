public import Cardinal
public import ISO_9075_2

extension SQL {
    @dynamicMemberLookup
    public protocol Definition<QueryValue>: SQL.Query.Expression where QueryValue: SQL.Table {
        static var all: [SQL.Column<QueryValue>] { get }

        static var writable: [SQL.Column<QueryValue>] { get }
    }
}

extension SQL.Definition {
    public var fragment: ISO.`9075`.`2`.Fragment {
        ISO.`9075`.`2`.Fragment(listing: Self.all) { $0.fragment }
    }

    @_disfavoredOverload
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Self, Member>
    ) -> Member {
        self[keyPath: keyPath]
    }

    public static var _columnWidth: Cardinal {
        QueryValue._columnWidth
    }

    public var _allFragments: [ISO.`9075`.`2`.Fragment] {
        Self.all.map(\.fragment)
    }
}
