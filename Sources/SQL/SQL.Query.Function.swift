public import ISO_9075_2
public import Time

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
            "\(ISO.`9075`.`2`.Keyword.roundOpen)round(\(ISO.`9075`.`2`.Keyword.roundOperandOpen)\(self)\(ISO.`9075`.`2`.Keyword.roundOperandClose)\(precision.map { precision -> ISO.`9075`.`2`.Fragment in ", \(ISO.`9075`.`2`.Keyword.roundPrecisionOpen)\(precision)\(ISO.`9075`.`2`.Keyword.roundPrecisionClose)" } ?? ""))\(ISO.`9075`.`2`.Keyword.roundClose)",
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
        SQL.Query.Coalesce([lhs.fragment, rhs.fragment])
    }

    public static func ?? (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> SQL.Query.Coalesce<QueryValue> {
        SQL.Query.Coalesce([lhs.fragment, rhs.fragment])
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
        let from = SQL.Expression("CAST(\(offset) AS INTEGER)", as: Int.self)
        guard let length else { return SQL.Query.Function("substr", self, from) }
        return SQL.Query.Function("substr", self, from, SQL.Expression("CAST(\(length) AS INTEGER)", as: Int.self))
    }

    public func hasSuffix(_ suffix: String) -> some SQL.Query.Expression<Bool> {
        // swift-linter:disable:next string utf8 scanning
        // REASON: SQL length and substr count characters, not bytes, so the suffix is counted the same way.
        let count = suffix.unicodeScalars.count
        let long: some SQL.Query.Expression<Bool> = length() >= count
        let ends: some SQL.Query.Expression<Bool> = substr(length() - (count - 1)).eq(suffix)
        return long && ends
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
        let name: ISO.`9075`.`2`.Fragment
        let arguments: [ISO.`9075`.`2`.Fragment]

        public init<each Argument: SQL.Query.Expression>(
            _ name: ISO.`9075`.`2`.Fragment,
            _ arguments: repeat each Argument
        ) {
            self.name = name
            self.arguments = .fragments(repeat each arguments)
        }
    }
}

extension SQL.Query.Function {
    public var fragment: ISO.`9075`.`2`.Fragment {
        "\(name)(\(ISO.`9075`.`2`.Fragment(listing: arguments) { $0 }))"
    }
}

extension SQL.Query.Expression where QueryValue: BinaryInteger & SQL.Query.Bindable {
    public func text() -> some SQL.Query.Expression<String> {
        SQL.Expression("CAST(\(self) AS TEXT)", as: String.self)
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable<Time.Instant?> {
    public func day() -> some SQL.Query.Expression<QueryValue> {
        SQL.Expression(
            "\(ISO.`9075`.`2`.Keyword.dayStartOpen)\(self)\(ISO.`9075`.`2`.Keyword.dayStartClose)",
            as: QueryValue.self
        )
    }

    public func adding(days: some SQL.Query.Expression<Int>) -> some SQL.Query.Expression<QueryValue> {
        SQL.Expression(
            "\(ISO.`9075`.`2`.Keyword.dayAddOpen)\(self)\(ISO.`9075`.`2`.Keyword.dayAddSeparator)\(days)\(ISO.`9075`.`2`.Keyword.dayAddClose)",
            as: QueryValue.self
        )
    }

    public func subtracting(days: some SQL.Query.Expression<Int>) -> some SQL.Query.Expression<QueryValue> {
        adding(days: -days)
    }
}

extension SQL.Query.Function: Swift.Sendable where QueryValue: Swift.Sendable {}
extension SQL.Query.Function: Swift.Equatable where QueryValue: Swift.Equatable {}
extension SQL.Query.Function: Swift.Hashable where QueryValue: Swift.Hashable {}
