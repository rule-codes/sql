public import ISO_9075_Foundation

extension SQL {
    public protocol QueryExpression<QueryValue> {
        associatedtype QueryValue

        var queryFragment: ISO.`9075`.Fragment { get }

        static var _columnWidth: Int { get }

        var _allFragments: [ISO.`9075`.Fragment] { get }
    }
}

extension SQL.QueryExpression {
    public static var _columnWidth: Int {
        1
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        [queryFragment]
    }
}

public func _columnWidth<Root, Value: SQL.QueryExpression>(_ keyPath: KeyPath<Root, Value>) -> Int {
    Value._columnWidth
}
