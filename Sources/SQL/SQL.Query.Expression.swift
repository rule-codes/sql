public import Cardinal
public import ISO_9075

extension SQL.Query {
    public protocol Expression<QueryValue> {
        associatedtype QueryValue

        // swift-linter:disable:next compound identifier
        // REASON: every table, table-columns and selection type has this member beside the members @Table makes from the column names; the `query` word keeps it apart from a column named `fragment` or `output`.
        var queryFragment: ISO.`9075`.Fragment { get }

        static var _columnWidth: Cardinal { get }

        var _allFragments: [ISO.`9075`.Fragment] { get }
    }
}

extension SQL.Query.Expression {
    public static var _columnWidth: Cardinal {
        1
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        [queryFragment]
    }
}

public func _columnWidth<Root, Value: SQL.Query.Expression>(_ keyPath: KeyPath<Root, Value>) -> Cardinal {
    Value._columnWidth
}
