public import ISO_9075_Foundation

extension SQL.Query.Expression where QueryValue: Swift.Collection {
    public func length() -> some SQL.Query.Expression<Int> {
        SQL.Query.Function("length", self)
    }
}

extension SQL.Query.Expression where QueryValue: FloatingPoint {
    public func round(
        _ precision: (some SQL.Query.Expression<Int>)? = Int?.none
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Expression(
            "\(ISO.`9075`.Keyword.roundOpen)round(\(ISO.`9075`.Keyword.roundOperandOpen)\(self)\(ISO.`9075`.Keyword.roundOperandClose)\(precision.map { precision -> ISO.`9075`.Fragment in ", \(ISO.`9075`.Keyword.roundPrecisionOpen)\(precision)\(ISO.`9075`.Keyword.roundPrecisionClose)" } ?? ""))\(ISO.`9075`.Keyword.roundClose)",
            as: QueryValue.self
        )
    }
}

extension SQL.Query.Expression
where QueryValue: _OptionalPromotable, QueryValue._Optionalized.Wrapped: Numeric {
    public func abs() -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Function("abs", self)
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable {
    public func nullif<Other: SQL.Query.Expression>(
        _ other: Other
    ) -> SQL.Expression<QueryValue._Optionalized>
    where
        Other.QueryValue: _OptionalPromotable,
        Other.QueryValue._Optionalized == QueryValue._Optionalized
    {
        SQL.Expression(SQL.Query.Function("nullif", self, other))
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalProtocol {
    public static func ?? (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue.Wrapped>
    ) -> SQL.Query.Coalesce<QueryValue.Wrapped> {
        SQL.Query.Coalesce([lhs.queryFragment, rhs.queryFragment])
    }

    public static func ?? (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> SQL.Query.Coalesce<QueryValue> {
        SQL.Query.Coalesce([lhs.queryFragment, rhs.queryFragment])
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable<String?> {
    public func lower() -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Function("lower", self)
    }
}

extension SQL.Query.Expression where QueryValue == String {
    public func ltrim(
        _ characters: (some SQL.Query.Expression<QueryValue>)? = QueryValue?.none
    ) -> some SQL.Query.Expression<QueryValue> {
        guard let characters else { return SQL.Query.Function("ltrim", self) }
        return SQL.Query.Function("ltrim", self, characters)
    }

    public func octets() -> some SQL.Query.Expression<Int> {
        SQL.Query.Function("octet_length", self)
    }

    @available(*, deprecated, renamed: "octets()")
    public func octetLength() -> some SQL.Query.Expression<Int> {
        octets()
    }
}

extension SQL.Query.Expression where QueryValue == String {
    public func replace(
        _ other: some SQL.Query.Expression<QueryValue>,
        _ replacement: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Function("replace", self, other, replacement)
    }

    public func rtrim(
        _ characters: (some SQL.Query.Expression<QueryValue>)? = QueryValue?.none
    ) -> some SQL.Query.Expression<QueryValue> {
        guard let characters else { return SQL.Query.Function("rtrim", self) }
        return SQL.Query.Function("rtrim", self, characters)
    }

    public func substr(
        _ offset: some SQL.Query.Expression<Int>,
        _ length: (some SQL.Query.Expression<Int>)? = Int?.none
    ) -> some SQL.Query.Expression<QueryValue> {
        guard let length else { return SQL.Query.Function("substr", self, offset) }
        return SQL.Query.Function("substr", self, offset, length)
    }

    public func trim(
        _ characters: (some SQL.Query.Expression<QueryValue>)? = QueryValue?.none
    ) -> some SQL.Query.Expression<QueryValue> {
        guard let characters else { return SQL.Query.Function("trim", self) }
        return SQL.Query.Function("trim", self, characters)
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable<String?> {
    public func upper() -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Function("upper", self)
    }
}

extension SQL.Query {
    public struct Function<QueryValue>: SQL.Query.Expression {
        let name: ISO.`9075`.Fragment
        let arguments: [ISO.`9075`.Fragment]

        public init<each Argument: SQL.Query.Expression>(
            _ name: ISO.`9075`.Fragment,
            _ arguments: repeat each Argument
        ) {
            self.name = name
            self.arguments = Array(repeat each arguments)
        }
    }
}

extension SQL.Query.Function {
    public var queryFragment: ISO.`9075`.Fragment {
        "\(name)(\(arguments.joined(separator: ", ")))"
    }
}

extension SQL.Query {
    public struct Coalesce<QueryValue>: SQL.Query.Expression {
        private let arguments: [ISO.`9075`.Fragment]

        fileprivate init(_ arguments: [ISO.`9075`.Fragment]) {
            self.arguments = arguments
        }
    }
}

extension SQL.Query.Coalesce {
    public var queryFragment: ISO.`9075`.Fragment {
        "coalesce(\(arguments.joined(separator: ", ")))"
    }

    public static func ?? <T: _OptionalProtocol<QueryValue>>(
        lhs: some SQL.Query.Expression<T>,
        rhs: Self
    ) -> SQL.Query.Coalesce<QueryValue> {
        Self([lhs.queryFragment] + rhs.arguments)
    }
}

extension SQL.Query.Coalesce where QueryValue: _OptionalProtocol {
    public static func ?? (
        lhs: some SQL.Query.Expression<QueryValue>,
        rhs: Self
    ) -> Self {
        Self([lhs.queryFragment] + rhs.arguments)
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Function")
    public typealias QueryFunction<QueryValue> = SQL.Query.Function<QueryValue>

    @available(*, deprecated, renamed: "SQL.Query.Coalesce")
    public typealias CoalesceFunction<QueryValue> = SQL.Query.Coalesce<QueryValue>
}
