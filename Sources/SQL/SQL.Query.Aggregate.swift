public import ISO_9075_Foundation

extension SQL.Query.Expression where QueryValue: SQL.Query.Bindable {
    public func count(
        distinct isDistinct: Bool = false,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<Int> {
        SQL.Query.Aggregate(
            "count",
            distinct: isDistinct,
            [queryFragment],
            filter: filter?.queryFragment
        )
    }
}

extension SQL.Query.Expression where QueryValue: SQL.Query.Bindable & _OptionalPromotable {
    public func max(
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<QueryValue._Optionalized.Wrapped?> {
        SQL.Query.Aggregate("max", [queryFragment], filter: filter?.queryFragment)
    }

    public func min(
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<QueryValue._Optionalized.Wrapped?> {
        SQL.Query.Aggregate("min", [queryFragment], filter: filter?.queryFragment)
    }
}

extension SQL.Query.Expression
where QueryValue: _OptionalPromotable, QueryValue._Optionalized.Wrapped: Numeric {
    public func avg(
        distinct isDistinct: Bool = false,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> some SQL.Query.Expression<Double?> {
        SQL.Query.Aggregate(
            "avg",
            distinct: isDistinct,
            [queryFragment],
            filter: filter?.queryFragment
        )
    }

    public func sum(
        distinct isDistinct: Bool = false,
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> SQL.Expression<QueryValue._Optionalized> {
        SQL.Expression(
            SQL.Query.Aggregate<QueryValue._Optionalized>(
                "sum",
                distinct: isDistinct,
                [queryFragment],
                filter: filter?.queryFragment
            )
            .queryFragment
        )
    }
}

extension SQL.Query.Expression where Self == SQL.Query.Aggregate<Int> {
    public static func count(
        filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
    ) -> Self {
        SQL.Query.Aggregate("count", ["*"], filter: filter?.queryFragment)
    }
}

extension SQL.Query {
    public struct Aggregate<QueryValue>: SQL.Query.Expression, Sendable {
        var name: ISO.`9075`.Fragment
        var isDistinct: Bool
        var arguments: [ISO.`9075`.Fragment]
        var order: ISO.`9075`.Fragment?
        var filter: ISO.`9075`.Fragment?

        public init<each Argument: SQL.Query.Expression>(
            _ name: String,
            distinct isDistinct: Bool = false,
            _ arguments: repeat each Argument,
            order: (some SQL.Query.Expression)? = Bool?.none,
            filter: (some SQL.Query.Expression<Bool>)? = Bool?.none
        ) {
            self.init(
                ISO.`9075`.Fragment(quote: name),
                distinct: isDistinct,
                Array(repeat each arguments),
                order: order?.queryFragment,
                filter: filter?.queryFragment
            )
        }

        public init(
            _ name: ISO.`9075`.Fragment,
            distinct isDistinct: Bool = false,
            _ arguments: [ISO.`9075`.Fragment] = [],
            order: ISO.`9075`.Fragment? = nil,
            filter: ISO.`9075`.Fragment? = nil
        ) {
            self.name = name
            self.isDistinct = isDistinct
            self.arguments = arguments
            self.order = order
            self.filter = filter
        }
    }
}

extension SQL.Query.Aggregate {
    public var queryFragment: ISO.`9075`.Fragment {
        var query: ISO.`9075`.Fragment = "\(name)("
        if isDistinct {
            query.append("DISTINCT ")
        }
        query.append(arguments.joined(separator: ", "))
        if let order {
            query.append(" ORDER BY \(order)")
        }
        query.append(")")
        if let filter {
            query.append(" FILTER (WHERE \(filter))")
        }
        return query
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Aggregate")
    public typealias AggregateFunctionExpression<QueryValue> = SQL.Query.Aggregate<QueryValue>
}
