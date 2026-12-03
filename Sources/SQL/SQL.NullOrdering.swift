public import ISO_9075_Foundation
public import Order

extension SQL.QueryExpression where QueryValue: SQL.QueryBindable {
    public func asc(nulls nullOrdering: SQL.NullOrdering? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: .ascending, nullOrdering: nullOrdering)
    }

    public func desc(nulls nullOrdering: SQL.NullOrdering? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: .descending, nullOrdering: nullOrdering)
    }

    public func ordered(_ direction: Order.Direction, nulls nullOrdering: SQL.NullOrdering? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: direction, nullOrdering: nullOrdering)
    }
}

extension SQL {
    public enum NullOrdering: Sendable, Hashable, CaseIterable {
        case first

        case last
    }
}

extension _OrderingTerm {
    public typealias QueryValue = Never

    public var base: some SQL.QueryExpression<Value> & Sendable {
        SQL.SQLQueryExpression(baseQueryFragment)
    }

    public var queryFragment: ISO.`9075`.Fragment {
        let direction: ISO.`9075`.Fragment =
            switch direction {
            case .ascending: "ASC"
            case .descending: "DESC"
            }
        let nulls: ISO.`9075`.Fragment =
            switch nullOrdering {
            case .first: " NULLS FIRST"
            case .last: " NULLS LAST"
            case nil: ""
            }
        return "\(baseQueryFragment) \(direction)\(nulls)"
    }
}
