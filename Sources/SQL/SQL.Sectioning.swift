public import ISO_9075

extension SQL {
    @frozen public struct Sectioning<Key>: Swift.Sendable {
        let select: ISO.`9075`.Fragment
        let order: ISO.`9075`.Fragment

        public init(_ expression: some SQL.Query.Expression<Key>) {
            select = expression.fragment
            order = expression.fragment
        }

        public init(_ orderingTerm: _OrderingTerm<Key>) {
            select = orderingTerm.operand
            order = orderingTerm.fragment
        }
    }
}
