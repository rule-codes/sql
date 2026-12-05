public import ISO_9075_Foundation
public import Order

extension SQL.Query.Expression where QueryValue: SQL.Query.Bindable {
    public func asc(nulls: SQL.Nulls? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: .ascending, nulls: nulls)
    }

    public func desc(nulls: SQL.Nulls? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: .descending, nulls: nulls)
    }

    public func ordered(_ direction: Order.Direction, nulls: SQL.Nulls? = nil) -> _OrderingTerm<QueryValue> {
        _OrderingTerm(base: self, direction: direction, nulls: nulls)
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
        SQL.Expression(operand)
    }

    public var queryFragment: ISO.`9075`.Fragment {
        let direction: ISO.`9075`.Fragment =
            switch direction {
            case .ascending: "ASC"
            case .descending: "DESC"
            }
        let nulls: ISO.`9075`.Fragment =
            switch nulls {
            case .first: " NULLS FIRST"
            case .last: " NULLS LAST"
            case nil: ""
            }
        return "\(operand) \(direction)\(nulls)"
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Nulls")
    public typealias NullOrdering = SQL.Nulls
}
