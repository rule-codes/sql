public import ISO_9075_2
public import Order

public struct _OrderingTerm<Value>: SQL.Query.Expression, Sendable {
    public var operand: ISO.`9075`.`2`.Fragment

    public let direction: Order.Direction
    public let nulls: SQL.Nulls?

    init(base: some SQL.Query.Expression<Value>, direction: Order.Direction, nulls: SQL.Nulls?) where Value: _Orderable {
        self.operand = base.fragment
        self.direction = direction
        self.nulls = nulls ?? SQL.Nulls(ordering: Value.self, direction)
    }
}
