public import ISO_9075_2

extension SQL {
    @frozen public struct Sectioning<Key>: Swift.Sendable {
        let select: ISO.`9075`.`2`.Fragment
        let order: ISO.`9075`.`2`.Fragment

        public init(_ expression: some SQL.Query.Expression<Key>) {
            select = expression.fragment
            order = expression.orderings.joined(separator: ", ")
        }

        public init(_ orderingTerm: _OrderingTerm<Key>) {
            select = orderingTerm.operand
            order = orderingTerm.fragment
        }
    }
}
