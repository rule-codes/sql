public import ISO_9075_Foundation

extension SQL {
    @dynamicMemberLookup
    public protocol Definition<QueryValue>: SQL.Query.Expression where QueryValue: SQL.Table {
        static var allColumns: [SQL.Column<QueryValue>] { get }

        static var writableColumns: [SQL.Column<QueryValue>] { get }
    }
}

extension SQL.Definition {
    public var queryFragment: ISO.`9075`.Fragment {
        Self.allColumns.map(\.queryFragment).joined(separator: ", ")
    }

    @_disfavoredOverload
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Self, Member>
    ) -> Member {
        self[keyPath: keyPath]
    }

    public static var _columnWidth: Int {
        QueryValue._columnWidth
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        Self.allColumns.map(\.queryFragment)
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Definition")
    public typealias TableDefinition = SQL.Definition
}
