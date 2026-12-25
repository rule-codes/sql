public import ISO_9075_2

extension SQL.Query.Expression where QueryValue: SQL.Query.Bindable {
    public func count(
        quantifier: SQL.Quantifier = .all,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<Int> {
        SQL.Query.Aggregate(
            "count",
            quantifier: quantifier,
            [fragment],
            filter: filter?.fragment
        )
    }
}

extension SQL.Query.Expression where QueryValue: SQL.Query.Bindable & _OptionalPromotable {
    public func max(
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<QueryValue._Optionalized.Wrapped?> {
        SQL.Query.Aggregate("max", [fragment], filter: filter?.fragment)
    }

    public func min(
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<QueryValue._Optionalized.Wrapped?> {
        SQL.Query.Aggregate("min", [fragment], filter: filter?.fragment)
    }
}

extension SQL.Query.Expression
where QueryValue: _OptionalPromotable, QueryValue._Optionalized.Wrapped: Numeric {
    public func avg(
        quantifier: SQL.Quantifier = .all,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<Double?> {
        SQL.Query.Aggregate(
            "avg",
            quantifier: quantifier,
            [fragment],
            filter: filter?.fragment
        )
    }

    public func sum(
        quantifier: SQL.Quantifier = .all,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> SQL.Expression<QueryValue._Optionalized> {
        SQL.Expression(
            SQL.Query.Aggregate<QueryValue._Optionalized>(
                "sum",
                quantifier: quantifier,
                [fragment],
                filter: filter?.fragment
            )
            .fragment
        )
    }
}

extension SQL.Query.Expression where Self == SQL.Query.Aggregate<Int> {
    public static func count(
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> Self {
        SQL.Query.Aggregate("count", ["*"], filter: filter?.fragment)
    }
}

extension SQL.Query {
    public struct Aggregate<QueryValue>: SQL.Query.Expression, Sendable {
        var name: ISO.`9075`.`2`.Fragment
        var quantifier: SQL.Quantifier
        var arguments: [ISO.`9075`.`2`.Fragment]
        var order: ISO.`9075`.`2`.Fragment?
        var group: ISO.`9075`.`2`.Fragment?
        var filter: ISO.`9075`.`2`.Fragment?

        public init<each Argument: SQL.Query.Expression, Ordering: SQL.Query.Expression, Grouping: SQL.Query.Expression>(
            _ name: String,
            quantifier: SQL.Quantifier = .all,
            _ arguments: repeat each Argument,
            order: Ordering? = Bool?.none,
            within group: Grouping? = Bool?.none,
            filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
        ) where Ordering.QueryValue: _Orderable, Grouping.QueryValue: _Orderable {
            self.init(
                ISO.`9075`.`2`.Fragment(quote: name),
                quantifier: quantifier,
                .fragments(repeat each arguments),
                order: order?.orderings.joined(separator: ", "),
                within: group?.orderings.joined(separator: ", "),
                filter: filter?.fragment
            )
        }

        public init(
            _ name: ISO.`9075`.`2`.Fragment,
            quantifier: SQL.Quantifier = .all,
            _ arguments: [ISO.`9075`.`2`.Fragment] = [],
            order: ISO.`9075`.`2`.Fragment? = nil,
            within group: ISO.`9075`.`2`.Fragment? = nil,
            filter: ISO.`9075`.`2`.Fragment? = nil
        ) {
            self.name = name
            self.quantifier = quantifier
            self.arguments = arguments
            self.order = order
            self.group = group
            self.filter = filter
        }
    }
}

extension SQL.Query.Aggregate {
    public var fragment: ISO.`9075`.`2`.Fragment {
        var query = ISO.`9075`.`2`.Fragment()
        query.segments.reserveCapacity(arguments.reduce(name.segments.count + 2) { $0 + $1.segments.count + 1 })
        query.append(name)
        query.append(sql: quantifier == .distinct ? "(DISTINCT " : "(")
        query.append(arguments, separator: ", ")
        if let order {
            query.append(sql: " ORDER BY ")
            query.append(order)
        }
        query.append(sql: ")")
        if let group {
            query.append(sql: " WITHIN GROUP (ORDER BY ")
            query.append(group)
            query.append(sql: ")")
        }
        if let filter {
            query.append(sql: " FILTER (WHERE ")
            query.append(filter)
            query.append(sql: ")")
        }
        return query
    }
}

extension SQL.Query.Aggregate {
    public func over() -> SQL.Window.Function<QueryValue> {
        SQL.Window.Function(aggregate: self)
    }

    public func over(
        _ specify: (SQL.Window.Specification) -> SQL.Window.Specification
    ) -> SQL.Window.Function<QueryValue> {
        SQL.Window.Function(aggregate: self).over(specify)
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable<String?> {
    public func concatenated<Ordering: SQL.Query.Expression>(
        separator: String,
        order: Ordering? = Bool?.none,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<String?> where Ordering.QueryValue: _Orderable {
        SQL.Query.Aggregate<String?>(
            "string_agg",
            [fragment, "\(bind: separator)"],
            order: order?.orderings.joined(separator: ", "),
            filter: filter?.fragment
        )
    }
}

extension SQL.Query.Aggregate: Swift.Equatable where QueryValue: Swift.Equatable {}
extension SQL.Query.Aggregate: Swift.Hashable where QueryValue: Swift.Hashable {}
