public import Cardinal
public import ISO_9075_2

extension SQL.Query {
    public protocol Expression<QueryValue> {
        associatedtype QueryValue

        var fragment: ISO.`9075`.`2`.Fragment { get }

        static var _columnWidth: Cardinal { get }

        var _allFragments: [ISO.`9075`.`2`.Fragment] { get }
    }
}

extension SQL.Query.Expression {
    public static var _columnWidth: Cardinal {
        1
    }

    public var _allFragments: [ISO.`9075`.`2`.Fragment] {
        [fragment]
    }
}

public func _columnWidth<Root, Value: SQL.Query.Expression>(_ keyPath: KeyPath<Root, Value>) -> Cardinal {
    Value._columnWidth
}

#if Tagged
    public import Tagged

    extension SQL.Query.Expression {
        public func untagged<Tag: ~Copyable & ~Escapable, Underlying>() -> some SQL.Query.Expression<Underlying>
        where QueryValue == Tagged<Tag, Underlying> {
            SQL.Expression(fragment, as: Underlying.self)
        }
    }
#endif
