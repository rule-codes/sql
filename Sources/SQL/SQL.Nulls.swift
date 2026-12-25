public import ISO_9075_2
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

extension SQL.Nulls {
    init?<Value: _Orderable>(ordering _: Value.Type, _ direction: Order.Direction) {
        #if hasFeature(Embedded)
            guard Value.self == Value._Optionalized.self else { return nil }
        #else
            guard Value.self is any _OptionalProtocol.Type else { return nil }
        #endif
        switch direction {
        case .ascending: self = .last
        case .descending: self = .first
        }
    }

    var fragment: ISO.`9075`.`2`.Fragment {
        switch self {
        case .first: "NULLS FIRST"
        case .last: "NULLS LAST"
        }
    }
}

extension SQL.Query.Expression where QueryValue: _Orderable {
    var orderings: [ISO.`9075`.`2`.Fragment] {
        guard let nulls = SQL.Nulls(ordering: QueryValue.self, .ascending) else { return [fragment] }
        return _allFragments.map { "\($0) \(nulls.fragment)" }
    }
}

extension _OrderingTerm {
    public typealias QueryValue = Never

    public var base: some SQL.Query.Expression<Value> & Sendable {
        SQL.Expression(operand)
    }

    public var fragment: ISO.`9075`.`2`.Fragment {
        let direction: ISO.`9075`.`2`.Fragment =
            switch direction {
            case .ascending: "ASC"
            case .descending: "DESC"
            }
        guard let nulls else { return "\(operand) \(direction)" }
        return "\(operand) \(direction) \(nulls.fragment)"
    }
}
