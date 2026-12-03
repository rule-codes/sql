public import ISO_9075_Foundation

extension SQL.QueryExpression where QueryValue: Swift.Collection {
    public func length() -> some SQL.QueryExpression<Int> {
        SQL.QueryFunction("length", self)
    }
}

extension SQL.QueryExpression where QueryValue: FloatingPoint {
    public func round(
        _ precision: (some SQL.QueryExpression<Int>)? = Int?.none
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.SQLQueryExpression(
            "\(ISO.`9075`.Keyword.roundOpen)round(\(ISO.`9075`.Keyword.roundOperandOpen)\(self)\(ISO.`9075`.Keyword.roundOperandClose)\(precision.map { precision -> ISO.`9075`.Fragment in ", \(ISO.`9075`.Keyword.roundPrecisionOpen)\(precision)\(ISO.`9075`.Keyword.roundPrecisionClose)" } ?? ""))\(ISO.`9075`.Keyword.roundClose)",
            as: QueryValue.self
        )
    }
}

extension SQL.QueryExpression
where QueryValue: _OptionalPromotable, QueryValue._Optionalized.Wrapped: Numeric {
    public func abs() -> some SQL.QueryExpression<QueryValue> {
        SQL.QueryFunction("abs", self)
    }
}

extension SQL.QueryExpression where QueryValue: _OptionalPromotable {
    public func nullif<Other: SQL.QueryExpression>(
        _ other: Other
    ) -> SQL.SQLQueryExpression<QueryValue._Optionalized>
    where
        Other.QueryValue: _OptionalPromotable,
        Other.QueryValue._Optionalized == QueryValue._Optionalized
    {
        SQL.SQLQueryExpression(SQL.QueryFunction("nullif", self, other))
    }
}

extension SQL.QueryExpression where QueryValue: _OptionalProtocol {
    public static func ?? (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue.Wrapped>
    ) -> SQL.CoalesceFunction<QueryValue.Wrapped> {
        SQL.CoalesceFunction([lhs.queryFragment, rhs.queryFragment])
    }

    public static func ?? (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> SQL.CoalesceFunction<QueryValue> {
        SQL.CoalesceFunction([lhs.queryFragment, rhs.queryFragment])
    }
}

extension SQL.QueryExpression where QueryValue: _OptionalPromotable<String?> {
    public func lower() -> some SQL.QueryExpression<QueryValue> {
        SQL.QueryFunction("lower", self)
    }
}

extension SQL.QueryExpression where QueryValue == String {
    public func ltrim(
        _ characters: (some SQL.QueryExpression<QueryValue>)? = QueryValue?.none
    ) -> some SQL.QueryExpression<QueryValue> {
        guard let characters else { return SQL.QueryFunction("ltrim", self) }
        return SQL.QueryFunction("ltrim", self, characters)
    }

    public func octetLength() -> some SQL.QueryExpression<Int> {
        SQL.QueryFunction("octet_length", self)
    }
}

extension SQL.QueryExpression where QueryValue == String {
    public func replace(
        _ other: some SQL.QueryExpression<QueryValue>,
        _ replacement: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.QueryFunction("replace", self, other, replacement)
    }

    public func rtrim(
        _ characters: (some SQL.QueryExpression<QueryValue>)? = QueryValue?.none
    ) -> some SQL.QueryExpression<QueryValue> {
        guard let characters else { return SQL.QueryFunction("rtrim", self) }
        return SQL.QueryFunction("rtrim", self, characters)
    }

    public func substr(
        _ offset: some SQL.QueryExpression<Int>,
        _ length: (some SQL.QueryExpression<Int>)? = Int?.none
    ) -> some SQL.QueryExpression<QueryValue> {
        guard let length else { return SQL.QueryFunction("substr", self, offset) }
        return SQL.QueryFunction("substr", self, offset, length)
    }

    public func trim(
        _ characters: (some SQL.QueryExpression<QueryValue>)? = QueryValue?.none
    ) -> some SQL.QueryExpression<QueryValue> {
        guard let characters else { return SQL.QueryFunction("trim", self) }
        return SQL.QueryFunction("trim", self, characters)
    }
}

extension SQL.QueryExpression where QueryValue: _OptionalPromotable<String?> {
    public func upper() -> some SQL.QueryExpression<QueryValue> {
        SQL.QueryFunction("upper", self)
    }
}

extension SQL {
    public struct QueryFunction<QueryValue>: SQL.QueryExpression {
        let name: ISO.`9075`.Fragment
        let arguments: [ISO.`9075`.Fragment]

        public init<each Argument: SQL.QueryExpression>(
            _ name: ISO.`9075`.Fragment,
            _ arguments: repeat each Argument
        ) {
            self.name = name
            self.arguments = Array(repeat each arguments)
        }
    }
}

extension SQL.QueryFunction {
    public var queryFragment: ISO.`9075`.Fragment {
        "\(name)(\(arguments.joined(separator: ", ")))"
    }
}

extension SQL {
    public struct CoalesceFunction<QueryValue>: SQL.QueryExpression {
        private let arguments: [ISO.`9075`.Fragment]

        fileprivate init(_ arguments: [ISO.`9075`.Fragment]) {
            self.arguments = arguments
        }
    }
}

extension SQL.CoalesceFunction {
    public var queryFragment: ISO.`9075`.Fragment {
        "coalesce(\(arguments.joined(separator: ", ")))"
    }

    public static func ?? <T: _OptionalProtocol<QueryValue>>(
        lhs: some SQL.QueryExpression<T>,
        rhs: Self
    ) -> SQL.CoalesceFunction<QueryValue> {
        Self([lhs.queryFragment] + rhs.arguments)
    }
}

extension SQL.CoalesceFunction where QueryValue: _OptionalProtocol {
    public static func ?? (
        lhs: some SQL.QueryExpression<QueryValue>,
        rhs: Self
    ) -> Self {
        Self([lhs.queryFragment] + rhs.arguments)
    }
}
