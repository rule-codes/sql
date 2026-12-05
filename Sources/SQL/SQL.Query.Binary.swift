public import ISO_9075_Foundation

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
            self.lhs = lhs.queryFragment
            self.operator = `operator`
            self.rhs = rhs.queryFragment
        }
    }
}

extension SQL.Query.Binary {
    public var queryFragment: ISO.`9075`.Fragment {
        "(\(lhs)) \(`operator`) (\(rhs))"
    }
}
