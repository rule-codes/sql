public import ISO_9075_Foundation

extension SQL.Query {
    public protocol Expression<QueryValue> {
        associatedtype QueryValue

        // swift-linter:disable:next compound identifier
        // REASON: every table, table-columns and selection type has this member beside the members @Table makes from the column names; the `query` word keeps it apart from a column named `fragment` or `output`.
        var queryFragment: ISO.`9075`.Fragment { get }

        static var _columnWidth: Int { get }

        var _allFragments: [ISO.`9075`.Fragment] { get }
    }
}

extension SQL.Query.Expression {
    public static var _columnWidth: Int {
        1
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        [queryFragment]
    }
}

public func _columnWidth<Root, Value: SQL.Query.Expression>(_ keyPath: KeyPath<Root, Value>) -> Int {
    Value._columnWidth
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Expression")
    public typealias QueryExpression = SQL.Query.Expression
}
