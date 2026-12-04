public import ISO_9075_Foundation
public import Order

extension SQL.Query.Expression where QueryValue: SQL.Query.Bindable {
    public func asc(nulls nullOrdering: SQL.Nulls? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: .ascending, nullOrdering: nullOrdering)
    }

    public func desc(nulls nullOrdering: SQL.Nulls? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: .descending, nullOrdering: nullOrdering)
    }

    public func ordered(_ direction: Order.Direction, nulls nullOrdering: SQL.Nulls? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: direction, nullOrdering: nullOrdering)
    }
}

extension SQL {
    public enum Nulls: Sendable, Hashable, CaseIterable {
        case first

        case last
    }
}

extension _OrderingTerm {
    public typealias QueryValue = Never

    public var base: some SQL.Query.Expression<Value> & Sendable {
        SQL.Expression(baseQueryFragment)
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

extension SQL {
    @available(*, deprecated, renamed: "SQL.Nulls")
    public typealias NullOrdering = SQL.Nulls
}
