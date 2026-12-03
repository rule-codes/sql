public import ISO_9075_Foundation
public import Order

public struct _OrderingTerm<Value>: SQL.QueryExpression, Sendable {
    public var baseQueryFragment: ISO.`9075`.Fragment

    public let direction: Order.Direction
    public let nullOrdering: SQL.NullOrdering?

    init(base: some SQL.QueryExpression<Value>, direction: Order.Direction, nullOrdering: SQL.NullOrdering?) {
        self.baseQueryFragment = base.queryFragment
        self.direction = direction
        self.nullOrdering = nullOrdering
    }
}
