public import ISO_9075_2

extension SQL {
    @frozen public struct Sectioning<Key>: Swift.Sendable {
        let select: ISO.`9075`.`2`.Fragment
        let order: ISO.`9075`.`2`.Fragment

        public init(_ expression: some SQL.Query.Expression<Key>) where Key: _Orderable {
            select = expression.fragment
            order = ISO.`9075`.`2`.Fragment(listing: expression.orderings) { $0 }
        }

        public init(_ orderingTerm: _OrderingTerm<Key>) {
            select = orderingTerm.operand
            order = orderingTerm.fragment
        }
    }
}

extension SQL.Sectioning: Swift.Equatable where Key: Swift.Equatable {}
extension SQL.Sectioning: Swift.Hashable where Key: Swift.Hashable {}
