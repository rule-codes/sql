public import ISO_9075_Foundation
public import Order

public struct _OrderingTerm<Value>: SQL.Query.Expression, Sendable {
    public var baseQueryFragment: ISO.`9075`.Fragment

    public let direction: Order.Direction
    public let nullOrdering: SQL.Nulls?

    init(base: some SQL.Query.Expression<Value>, direction: Order.Direction, nullOrdering: SQL.Nulls?) {
        self.baseQueryFragment = base.queryFragment
        self.direction = direction
        self.nullOrdering = nullOrdering
    }
}
