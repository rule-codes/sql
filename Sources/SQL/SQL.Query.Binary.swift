public import ISO_9075

extension SQL.Query {
    public struct Binary<QueryValue>: SQL.Query.Expression {
        let lhs: ISO.`9075`.Fragment
        let `operator`: ISO.`9075`.Fragment
        let rhs: ISO.`9075`.Fragment

        public init(
            lhs: some SQL.Query.Expression,
            operator: ISO.`9075`.Fragment,
            rhs: some SQL.Query.Expression
        ) {
            self.lhs = lhs.fragment
            self.operator = `operator`
            self.rhs = rhs.fragment
        }
    }
}

extension SQL.Query.Binary {
    public var fragment: ISO.`9075`.Fragment {
        "(\(lhs)) \(`operator`) (\(rhs))"
    }
}

extension SQL.Query.Binary: Swift.Sendable where QueryValue: Swift.Sendable {}
extension SQL.Query.Binary: Swift.Equatable where QueryValue: Swift.Equatable {}
extension SQL.Query.Binary: Swift.Hashable where QueryValue: Swift.Hashable {}
