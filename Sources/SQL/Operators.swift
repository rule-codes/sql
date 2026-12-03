public import ISO_9075_Foundation

extension SQL.QueryExpression where QueryValue: SQL.QueryRepresentable {
    public func eq(_ other: some SQL.QueryExpression<QueryValue>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "=", rhs: other)
    }

    public func neq(_ other: some SQL.QueryExpression<QueryValue>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "<>", rhs: other)
    }

    public func `is`<Other: SQL.QueryRepresentable>(
        _ other: some SQL.QueryExpression<Other>
    ) -> some SQL.QueryExpression<Bool>
    where QueryValue._Optionalized.Wrapped == Other._Optionalized.Wrapped {
        SQL.BinaryOperator(lhs: self, operator: "IS NOT DISTINCT FROM", rhs: other)
    }

    public func isNot<Other: SQL.QueryRepresentable>(
        _ other: some SQL.QueryExpression<QueryValue._Optionalized>
    ) -> some SQL.QueryExpression<Bool>
    where QueryValue._Optionalized.Wrapped == Other._Optionalized.Wrapped {
        SQL.BinaryOperator(lhs: self, operator: "IS DISTINCT FROM", rhs: other)
    }

    @available(*, unavailable, message: "Use 'eq' (or 'is') instead.")
    public static func == (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: lhs, operator: "=", rhs: rhs)
    }

    @available(*, unavailable, message: "Use 'eq' (or 'is') instead.")
    public static func == (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue?>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: lhs, operator: "=", rhs: rhs)
    }

    @available(*, unavailable, message: "Use 'eq' (or 'is') instead.")
    public static func == (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue.Wrapped>
    ) -> some SQL.QueryExpression<Bool> where QueryValue: _OptionalProtocol {
        SQL.BinaryOperator(lhs: lhs, operator: "=", rhs: rhs)
    }

    @available(
        *,
        unavailable,
        message: "Use 'neq' or 'isNot' instead."
    )
    public static func != (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: lhs, operator: "<>", rhs: rhs)
    }

    @available(
        *,
        unavailable,
        message: "Use 'neq' or 'isNot' instead."
    )
    public static func != (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue?>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: lhs, operator: "<>", rhs: rhs)
    }

    @available(
        *,
        unavailable,
        message: "Use 'neq' or 'isNot' instead."
    )
    public static func != (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue.Wrapped>
    ) -> some SQL.QueryExpression<Bool> where QueryValue: _OptionalProtocol {
        SQL.BinaryOperator(lhs: lhs, operator: "<>", rhs: rhs)
    }
}

extension SQL.QueryExpression where QueryValue: SQL.QueryRepresentable & SQL.QueryExpression {
    @_documentation(visibility: private)
    public func `is`(
        _ other: _Null<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "IS NOT DISTINCT FROM", rhs: other)
    }

    @_documentation(visibility: private)
    public func isNot(
        _ other: _Null<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "IS DISTINCT FROM", rhs: other)
    }
}

public struct _Null<Wrapped: SQL.QueryExpression>: SQL.QueryExpression {
}

extension _Null {
    public typealias QueryValue = Wrapped?

    public var queryFragment: ISO.`9075`.Fragment {
        Wrapped?.none.queryFragment
    }
}

extension _Null: ExpressibleByNilLiteral {
    public init(nilLiteral: ()) {}
}

extension SQL.QueryExpression where QueryValue: SQL.QueryRepresentable & _OptionalProtocol {
    @_documentation(visibility: private)
    public func eq(_ other: some SQL.QueryExpression<QueryValue.Wrapped>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "=", rhs: other)
    }

    @_documentation(visibility: private)
    public func neq(_ other: some SQL.QueryExpression<QueryValue.Wrapped>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "<>", rhs: other)
    }

    @_documentation(visibility: private)
    public func eq(_ other: some SQL.QueryExpression<QueryValue>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "=", rhs: other)
    }

    @_documentation(visibility: private)
    public func neq(_ other: some SQL.QueryExpression<QueryValue>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "<>", rhs: other)
    }

    @_documentation(visibility: private)
    public func `is`(
        _ other: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "IS NOT DISTINCT FROM", rhs: other)
    }

    @_documentation(visibility: private)
    public func isNot(
        _ other: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "IS DISTINCT FROM", rhs: other)
    }
}

extension SQL.QueryExpression where QueryValue: _OptionalPromotable {
    public static func < (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        lhs.lt(rhs)
    }

    public static func > (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        lhs.gt(rhs)
    }

    public static func <= (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        lhs.lte(rhs)
    }

    public static func >= (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        lhs.gte(rhs)
    }

    public func lt(
        _ other: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "<", rhs: other)
    }

    public func gt(
        _ other: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: ">", rhs: other)
    }

    public func lte(
        _ other: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: "<=", rhs: other)
    }

    public func gte(
        _ other: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(lhs: self, operator: ">=", rhs: other)
    }
}

extension SQL.QueryExpression where QueryValue == Bool {
    public static func && (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        lhs.and(rhs)
    }

    public static func || (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        lhs.or(rhs)
    }

    public static prefix func ! (expression: Self) -> some SQL.QueryExpression<QueryValue> {
        expression.not()
    }

    public func and(_ other: some SQL.QueryExpression<QueryValue>) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: self, operator: "AND", rhs: other)
    }

    public func or(_ other: some SQL.QueryExpression<QueryValue>) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: self, operator: "OR", rhs: other)
    }

    public func not() -> some SQL.QueryExpression<QueryValue> {
        UnaryOperator(operator: "NOT", base: self)
    }
}

extension SQL.SQLQueryExpression<Bool> {
    public mutating func toggle() {
        self = Self(not())
    }
}

extension SQL.QueryExpression where QueryValue: Numeric {
    public static func + (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "+", rhs: rhs)
    }

    public static func - (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "-", rhs: rhs)
    }

    public static func * (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "*", rhs: rhs)
    }

    public static func / (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "/", rhs: rhs)
    }

    public static prefix func - (expression: Self) -> some SQL.QueryExpression<QueryValue> {
        UnaryOperator(operator: "-", base: expression, separator: "")
    }

    public static prefix func + (expression: Self) -> some SQL.QueryExpression<QueryValue> {
        UnaryOperator(operator: "+", base: expression, separator: "")
    }
}

@_documentation(visibility: private)
public prefix func - <QueryValue: Numeric>(
    expression: some SQL.QueryExpression<QueryValue>
) -> some SQL.QueryExpression<QueryValue> {
    SQL.SQLQueryExpression<QueryValue>(UnaryOperator(operator: "-", base: expression, separator: ""))
}

@_documentation(visibility: private)
public prefix func + <QueryValue: Numeric>(
    expression: some SQL.QueryExpression<QueryValue>
) -> some SQL.QueryExpression<QueryValue> {
    SQL.SQLQueryExpression<QueryValue>(UnaryOperator(operator: "+", base: expression, separator: ""))
}

extension SQL.SQLQueryExpression where QueryValue: Numeric {
    public static func += (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs + rhs)
    }

    public static func -= (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs - rhs)
    }

    public static func *= (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs * rhs)
    }

    public static func /= (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs / rhs)
    }

    public mutating func negate() {
        self = Self(-self)
    }
}

extension SQL.QueryExpression where QueryValue: BinaryInteger {
    public static func % (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue?> {
        SQL.BinaryOperator(lhs: lhs, operator: "%", rhs: rhs)
    }

    public static func & (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "&", rhs: rhs)
    }

    public static func | (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "|", rhs: rhs)
    }

    public static func << (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "<<", rhs: rhs)
    }

    public static func >> (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: ">>", rhs: rhs)
    }

    public static prefix func ~ (expression: Self) -> some SQL.QueryExpression<QueryValue> {
        UnaryOperator(operator: "~", base: expression, separator: "")
    }
}

@_documentation(visibility: private)
public prefix func ~ <QueryValue: BinaryInteger>(
    expression: some SQL.QueryExpression<QueryValue>
) -> some SQL.QueryExpression<QueryValue> {
    SQL.SQLQueryExpression<QueryValue>(UnaryOperator(operator: "~", base: expression, separator: ""))
}

extension SQL.SQLQueryExpression where QueryValue: BinaryInteger {
    public static func &= (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs & rhs)
    }

    public static func |= (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs | rhs)
    }

    public static func <<= (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs << rhs)
    }

    public static func >>= (lhs: inout Self, rhs: some SQL.QueryExpression<QueryValue>) {
        lhs = Self(lhs >> rhs)
    }
}

extension SQL.QueryExpression where QueryValue == String {
    public static func + (
        lhs: Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<QueryValue> {
        SQL.BinaryOperator(lhs: lhs, operator: "||", rhs: rhs)
    }

    public func like(
        _ pattern: some StringProtocol,
        escape: Character? = nil
    ) -> some SQL.QueryExpression<Bool> {
        LikeOperator(string: self, pattern: "\(pattern)", escape: escape)
    }

    public func contains(literal: some StringProtocol) -> some SQL.QueryExpression<Bool> {
        let escaped = String(literal)
            .replacing("\\", with: "\\\\")
            .replacing("%", with: "\\%")
            .replacing("_", with: "\\_")
        return like("%\(escaped)%", escape: "\\")
    }
}

extension SQL.SQLQueryExpression<String> {
    public static func += (
        lhs: inout Self,
        rhs: some SQL.QueryExpression<QueryValue>
    ) {
        lhs = Self(lhs + rhs)
    }

    public mutating func append(_ other: some SQL.QueryExpression<QueryValue>) {
        self += other
    }

    public mutating func append(contentsOf other: some SQL.QueryExpression<QueryValue>) {
        self += other
    }
}

extension SQL.QueryExpression where QueryValue: SQL.QueryExpression {
    /// Whether the value is one of `expression`'s elements. With no elements it is false, rendered as `(1 = 0)`:
    /// SQL has no empty list, and PostgreSQL refuses `IN ()`.
    public func `in`<S: Swift.Sequence>(_ expression: S) -> some SQL.QueryExpression<Bool>
    where S.Element: SQL.QueryExpression<QueryValue> {
        Membership(lhs: self, negated: false, elements: Array(expression))
    }

    /// Whether the value is none of `expression`'s elements. With no elements it is true, rendered as `(1 = 1)`.
    public func notIn<S: Swift.Sequence>(_ expression: S) -> some SQL.QueryExpression<Bool>
    where S.Element: SQL.QueryExpression<QueryValue> {
        Membership(lhs: self, negated: true, elements: Array(expression))
    }

    public func `in`(_ query: some SQL.Statement<QueryValue>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(
            lhs: self,
            operator: "IN",
            rhs: SQL.SQLQueryExpression("\(query.query)", as: Void.self)
        )
    }

    public func notIn(_ query: some SQL.Statement<QueryValue>) -> some SQL.QueryExpression<Bool> {
        SQL.BinaryOperator(
            lhs: self,
            operator: "NOT IN",
            rhs: SQL.SQLQueryExpression("\(query.query)", as: Void.self)
        )
    }

    public func between(
        _ lowerBound: some SQL.QueryExpression<QueryValue>,
        and upperBound: some SQL.QueryExpression<QueryValue>
    ) -> some SQL.QueryExpression<Bool> {
        SQL.SQLQueryExpression("\(self) BETWEEN \(lowerBound) AND \(upperBound)")
    }
}

extension SQL.PartialSelectStatement {
    public func exists() -> some SQL.QueryExpression<Bool> {
        SQL.SQLQueryExpression("EXISTS \(self.queryFragment)")
    }
}

extension SQL.Table {
    public static func exists() -> some SQL.QueryExpression<Bool> {
        all.exists()
    }
}

private struct UnaryOperator<QueryValue>: SQL.QueryExpression {
    let `operator`: ISO.`9075`.Fragment
    let base: ISO.`9075`.Fragment
    let separator: ISO.`9075`.Fragment

    init(operator: ISO.`9075`.Fragment, base: some SQL.QueryExpression, separator: ISO.`9075`.Fragment = " ") {
        self.operator = `operator`
        self.base = base.queryFragment
        self.separator = separator
    }
}

extension SQL {
    public struct BinaryOperator<QueryValue>: SQL.QueryExpression {
        let lhs: ISO.`9075`.Fragment
        let `operator`: ISO.`9075`.Fragment
        let rhs: ISO.`9075`.Fragment

        public init(
            lhs: some SQL.QueryExpression,
            operator: ISO.`9075`.Fragment,
            rhs: some SQL.QueryExpression
        ) {
            self.lhs = lhs.queryFragment
            self.operator = `operator`
            self.rhs = rhs.queryFragment
        }
    }
}

extension SQL.BinaryOperator {
    public var queryFragment: ISO.`9075`.Fragment {
        "(\(lhs)) \(`operator`) (\(rhs))"
    }
}

private struct LikeOperator<
    LHS: SQL.QueryExpression<String>,
    RHS: SQL.QueryExpression<String>
>: SQL.QueryExpression {
    let string: LHS
    let pattern: RHS
    let escape: Character?
}

extension Sequence where Element: SQL.QueryExpression, Element.QueryValue: SQL.QueryExpression {
    fileprivate typealias Expression = _SequenceExpression<Self>
}

/// `lhs IN (…)` or `lhs NOT IN (…)` over a list of values, which renders as a constant when the list is empty.
private struct Membership: SQL.QueryExpression {
    typealias QueryValue = Bool

    let queryFragment: ISO.`9075`.Fragment

    init<Element: SQL.QueryExpression>(lhs: some SQL.QueryExpression, negated: Bool, elements: [Element])
    where Element.QueryValue: SQL.QueryExpression {
        guard !elements.isEmpty else {
            queryFragment = negated ? "(1 = 1)" : "(1 = 0)"
            return
        }
        queryFragment =
            SQL.BinaryOperator<Bool>(
                lhs: lhs,
                operator: negated ? "NOT IN" : "IN",
                rhs: [Element].Expression(elements: elements)
            ).queryFragment
    }
}

private struct _SequenceExpression<S: Swift.Sequence>: SQL.QueryExpression
where S.Element: SQL.QueryExpression, S.Element.QueryValue: SQL.QueryExpression {
    let queryFragment: ISO.`9075`.Fragment
    init(elements: S) {
        queryFragment = elements.map { "(\($0.queryFragment))" }.joined(separator: ", ")
    }
}

extension UnaryOperator {
    var queryFragment: ISO.`9075`.Fragment {
        "\(`operator`)\(separator)(\(base))"
    }
}

extension LikeOperator {
    typealias QueryValue = Bool

    var queryFragment: ISO.`9075`.Fragment {
        var query: ISO.`9075`.Fragment = "(\(string.queryFragment) LIKE \(pattern.queryFragment)"
        if let escape {
            query.append(" ESCAPE \(bind: String(escape))")
        }
        query.append(")")
        return query
    }
}

extension _SequenceExpression {
    typealias QueryValue = S
}
