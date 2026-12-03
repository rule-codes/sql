public import ISO_9075_Foundation

extension SQL.QueryExpression where QueryValue: SQL.QueryBindable {
    public func count(
        distinct isDistinct: Bool = false,
        filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
    ) -> some SQL.QueryExpression<Int> {
        SQL.AggregateFunctionExpression(
            "count",
            distinct: isDistinct,
            [queryFragment],
            filter: filter?.queryFragment
        )
    }
}

extension SQL.QueryExpression where QueryValue: SQL.QueryBindable & _OptionalPromotable {
    public func max(
        filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
    ) -> some SQL.QueryExpression<QueryValue._Optionalized.Wrapped?> {
        SQL.AggregateFunctionExpression("max", [queryFragment], filter: filter?.queryFragment)
    }

    public func min(
        filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
    ) -> some SQL.QueryExpression<QueryValue._Optionalized.Wrapped?> {
        SQL.AggregateFunctionExpression("min", [queryFragment], filter: filter?.queryFragment)
    }
}

extension SQL.QueryExpression
where QueryValue: _OptionalPromotable, QueryValue._Optionalized.Wrapped: Numeric {
    public func avg(
        distinct isDistinct: Bool = false,
        filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
    ) -> some SQL.QueryExpression<Double?> {
        SQL.AggregateFunctionExpression(
            "avg",
            distinct: isDistinct,
            [queryFragment],
            filter: filter?.queryFragment
        )
    }

    public func sum(
        distinct isDistinct: Bool = false,
        filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
    ) -> SQL.SQLQueryExpression<QueryValue._Optionalized> {
        SQL.SQLQueryExpression(
            SQL.AggregateFunctionExpression<QueryValue._Optionalized>(
                "sum",
                distinct: isDistinct,
                [queryFragment],
                filter: filter?.queryFragment
            )
            .queryFragment
        )
    }
}

extension SQL.QueryExpression where Self == SQL.AggregateFunctionExpression<Int> {
    public static func count(
        filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
    ) -> Self {
        SQL.AggregateFunctionExpression("count", ["*"], filter: filter?.queryFragment)
    }
}

extension SQL {
    public struct AggregateFunctionExpression<QueryValue>: SQL.QueryExpression, Sendable {
        var name: ISO.`9075`.Fragment
        var isDistinct: Bool
        var arguments: [ISO.`9075`.Fragment]
        var order: ISO.`9075`.Fragment?
        var filter: ISO.`9075`.Fragment?

        public init<each Argument: SQL.QueryExpression>(
            _ name: String,
            distinct isDistinct: Bool = false,
            _ arguments: repeat each Argument,
            order: (some SQL.QueryExpression)? = Bool?.none,
            filter: (some SQL.QueryExpression<Bool>)? = Bool?.none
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

extension SQL.AggregateFunctionExpression {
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
