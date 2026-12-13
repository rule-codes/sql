public import ISO_9075
public import Order

public struct _OrderingTerm<Value>: SQL.Query.Expression, Sendable {
    public var operand: ISO.`9075`.Fragment

    public let direction: Order.Direction
    public let nulls: SQL.Nulls?

    init(base: some SQL.Query.Expression<Value>, direction: Order.Direction, nulls: SQL.Nulls?) {
        self.operand = base.queryFragment
        self.direction = direction
        self.nulls = nulls
    }
}
