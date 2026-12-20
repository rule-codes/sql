public import Cardinal
public import ISO_9075

extension SQL.Query {
    public protocol Expression<QueryValue> {
        associatedtype QueryValue

        var fragment: ISO.`9075`.Fragment { get }

        static var _columnWidth: Cardinal { get }

        var _allFragments: [ISO.`9075`.Fragment] { get }
    }
}

extension SQL.Query.Expression {
    public static var _columnWidth: Cardinal {
        1
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        [fragment]
    }
}

public func _columnWidth<Root, Value: SQL.Query.Expression>(_ keyPath: KeyPath<Root, Value>) -> Cardinal {
    Value._columnWidth
}
