public import Cardinal
public import ISO_9075_2
public import Order
public import Ordinal

extension SQL.Query.Partial {
    public func union(
        _ other: some SQL.Query.Partial<QueryValue>
    ) -> SQL.Compound<QueryValue> {
        union(.distinct, other)
    }

    public func union(
        _ quantifier: SQL.Quantifier,
        _ other: some SQL.Query.Partial<QueryValue>
    ) -> SQL.Compound<QueryValue> {
        SQL.Compound(lhs: self, operator: quantifier == .all ? .unionAll : .union, rhs: other)
    }

    public func intersect<F, J>(
        _ other: some SQL.Query.Select<QueryValue, F, J>
    ) -> SQL.Compound<QueryValue> {
        SQL.Compound(lhs: self, operator: .intersect, rhs: other)
    }

    public func except<F, J>(
        _ other: some SQL.Query.Select<QueryValue, F, J>
    ) -> SQL.Compound<QueryValue> {
        SQL.Compound(lhs: self, operator: .except, rhs: other)
    }
}

extension SQL {
    public struct Compound<QueryValue>: SQL.Query.Partial {
        let lhs: ISO.`9075`.`2`.Fragment
        let `operator`: ISO.`9075`.`2`.Fragment
        let rhs: ISO.`9075`.`2`.Fragment
        let hasUpsertParsingAmbiguity: Bool
        var orderings: [ISO.`9075`.`2`.Fragment] = []
        var bound: Cardinal?

        init(lhs: some SQL.Query.Partial, operator: Operator, rhs: some SQL.Query.Partial) {
            self.lhs = lhs.query
            self.operator = `operator`.fragment
            self.rhs = rhs.query
            hasUpsertParsingAmbiguity =
                self.rhs.isEmpty ? lhs._hasUpsertParsingAmbiguity : rhs._hasUpsertParsingAmbiguity
        }
    }
}

extension SQL.Compound {
    public func order(by column: Ordinal = .zero, _ direction: Order.Direction = .ascending) -> Self {
        var compound = self
        let position = Cardinal(column) + Cardinal.one
        let keyword: ISO.`9075`.`2`.Fragment =
            switch direction {
            case .ascending: "ASC"
            case .descending: "DESC"
            }
        compound.orderings.append("\(raw: position.description) \(keyword)")
        return compound
    }

    public func limit(_ count: Cardinal) -> Self {
        var compound = self
        compound.bound = count
        return compound
    }

    func limited(to bound: Cardinal) -> ISO.`9075`.`2`.Fragment {
        guard self.bound == nil, bound < Cardinal(UInt.max) else { return query }
        return limit(bound + 1).query
    }
}

extension SQL.Compound: SQL.Bounded {}

extension SQL.Compound {
    public var _hasUpsertParsingAmbiguity: Bool { hasUpsertParsingAmbiguity }
}

extension SQL.Compound {
    public typealias From = Never
    public typealias Joins = Never

    public var query: ISO.`9075`.`2`.Fragment {
        var query = operands
        guard !query.isEmpty else { return query }
        if !orderings.isEmpty {
            query.append("\(.newline)ORDER BY \(orderings.joined(separator: ", "))")
        }
        if let bound {
            query.append("\(.newline)LIMIT \(raw: bound.description)")
        }
        return query
    }

    var operands: ISO.`9075`.`2`.Fragment {
        let isUnion = `operator` != Operator.intersect.fragment && `operator` != Operator.except.fragment
        guard !lhs.isEmpty else { return isUnion ? rhs : "" }
        guard !rhs.isEmpty else { return `operator` == Operator.intersect.fragment ? "" : lhs }
        return "\(lhs)\(.newline)\(`operator`.indented())\(.newline)\(rhs)"
    }
}

extension SQL.Compound.Operator {
    fileprivate static var except: Self { Self(fragment: "EXCEPT") }
    fileprivate static var intersect: Self { Self(fragment: "INTERSECT") }
    fileprivate static var union: Self { Self(fragment: "UNION") }
    fileprivate static var unionAll: Self { Self(fragment: "UNION ALL") }
}

extension SQL.Compound: Swift.Sendable where QueryValue: Swift.Sendable {}
extension SQL.Compound: Swift.Equatable where QueryValue: Swift.Equatable {}
extension SQL.Compound: Swift.Hashable where QueryValue: Swift.Hashable {}
