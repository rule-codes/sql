public import ISO_9075_Foundation

extension SQL.Query.Expression where QueryValue: SQL.Query.Representable {
    public func eq(_ other: some SQL.Query.Expression<QueryValue>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "=", rhs: other)
    }

    public func neq(_ other: some SQL.Query.Expression<QueryValue>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "<>", rhs: other)
    }

    public func `is`<Other: SQL.Query.Representable>(
        _ other: some SQL.Query.Expression<Other>
    ) -> some SQL.Query.Expression<Bool>
    where QueryValue._Optionalized.Wrapped == Other._Optionalized.Wrapped {
        SQL.Query.Binary(lhs: self, operator: "IS NOT DISTINCT FROM", rhs: other)
    }

    public func isNot<Other: SQL.Query.Representable>(
        _ other: some SQL.Query.Expression<QueryValue._Optionalized>
    ) -> some SQL.Query.Expression<Bool>
    where QueryValue._Optionalized.Wrapped == Other._Optionalized.Wrapped {
        SQL.Query.Binary(lhs: self, operator: "IS DISTINCT FROM", rhs: other)
    }

    @available(*, unavailable, message: "Use 'eq' (or 'is') instead.")
    public static func == (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: lhs, operator: "=", rhs: rhs)
    }

    @available(*, unavailable, message: "Use 'eq' (or 'is') instead.")
    public static func == (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue?>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: lhs, operator: "=", rhs: rhs)
    }

    @available(*, unavailable, message: "Use 'eq' (or 'is') instead.")
    public static func == (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue.Wrapped>
    ) -> some SQL.Query.Expression<Bool> where QueryValue: _OptionalProtocol {
        SQL.Query.Binary(lhs: lhs, operator: "=", rhs: rhs)
    }

    @available(
        *,
        unavailable,
        message: "Use 'neq' or 'isNot' instead."
    )
    public static func != (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: lhs, operator: "<>", rhs: rhs)
    }

    @available(
        *,
        unavailable,
        message: "Use 'neq' or 'isNot' instead."
    )
    public static func != (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue?>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: lhs, operator: "<>", rhs: rhs)
    }

    @available(
        *,
        unavailable,
        message: "Use 'neq' or 'isNot' instead."
    )
    public static func != (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue.Wrapped>
    ) -> some SQL.Query.Expression<Bool> where QueryValue: _OptionalProtocol {
        SQL.Query.Binary(lhs: lhs, operator: "<>", rhs: rhs)
    }
}

extension SQL.Query.Expression where QueryValue: SQL.Query.Representable & SQL.Query.Expression {
    @_documentation(visibility: private)
    public func `is`(
        _ other: _Null<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "IS NOT DISTINCT FROM", rhs: other)
    }

    @_documentation(visibility: private)
    public func isNot(
        _ other: _Null<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "IS DISTINCT FROM", rhs: other)
    }
}

public struct _Null<Wrapped: SQL.Query.Expression>: SQL.Query.Expression {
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

extension SQL.Query.Expression where QueryValue: SQL.Query.Representable & _OptionalProtocol {
    @_documentation(visibility: private)
    public func eq(_ other: some SQL.Query.Expression<QueryValue.Wrapped>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "=", rhs: other)
    }

    @_documentation(visibility: private)
    public func neq(_ other: some SQL.Query.Expression<QueryValue.Wrapped>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "<>", rhs: other)
    }

    @_documentation(visibility: private)
    public func eq(_ other: some SQL.Query.Expression<QueryValue>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "=", rhs: other)
    }

    @_documentation(visibility: private)
    public func neq(_ other: some SQL.Query.Expression<QueryValue>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "<>", rhs: other)
    }

    @_documentation(visibility: private)
    public func `is`(
        _ other: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "IS NOT DISTINCT FROM", rhs: other)
    }

    @_documentation(visibility: private)
    public func isNot(
        _ other: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "IS DISTINCT FROM", rhs: other)
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalPromotable {
    public static func < (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        lhs.lt(rhs)
    }

    public static func > (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        lhs.gt(rhs)
    }

    public static func <= (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        lhs.lte(rhs)
    }

    public static func >= (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        lhs.gte(rhs)
    }

    public func lt(
        _ other: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "<", rhs: other)
    }

    public func gt(
        _ other: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: ">", rhs: other)
    }

    public func lte(
        _ other: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: "<=", rhs: other)
    }

    public func gte(
        _ other: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(lhs: self, operator: ">=", rhs: other)
    }
}

extension SQL.Query.Expression where QueryValue == Bool {
    public static func && (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        lhs.and(rhs)
    }

    public static func || (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        lhs.or(rhs)
    }

    public static prefix func ! (expression: Self) -> some SQL.Query.Expression<QueryValue> {
        expression.not()
    }

    public func and(_ other: some SQL.Query.Expression<QueryValue>) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: self, operator: "AND", rhs: other)
    }

    public func or(_ other: some SQL.Query.Expression<QueryValue>) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: self, operator: "OR", rhs: other)
    }

    public func not() -> some SQL.Query.Expression<QueryValue> {
        UnaryOperator(operator: "NOT", base: self)
    }
}

extension SQL.Expression<Bool> {
    public mutating func toggle() {
        self = Self(not())
    }
}

extension SQL.Query.Expression where QueryValue: Numeric {
    public static func + (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "+", rhs: rhs)
    }

    public static func - (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "-", rhs: rhs)
    }

    public static func * (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "*", rhs: rhs)
    }

    public static func / (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "/", rhs: rhs)
    }

    public static prefix func - (expression: Self) -> some SQL.Query.Expression<QueryValue> {
        UnaryOperator(operator: "-", base: expression, separator: "")
    }

    public static prefix func + (expression: Self) -> some SQL.Query.Expression<QueryValue> {
        UnaryOperator(operator: "+", base: expression, separator: "")
    }
}

@_documentation(visibility: private)
public prefix func - <QueryValue: Numeric>(
    expression: some SQL.Query.Expression<QueryValue>
) -> some SQL.Query.Expression<QueryValue> {
    SQL.Expression<QueryValue>(UnaryOperator(operator: "-", base: expression, separator: ""))
}

@_documentation(visibility: private)
public prefix func + <QueryValue: Numeric>(
    expression: some SQL.Query.Expression<QueryValue>
) -> some SQL.Query.Expression<QueryValue> {
    SQL.Expression<QueryValue>(UnaryOperator(operator: "+", base: expression, separator: ""))
}

extension SQL.Expression where QueryValue: Numeric {
    public static func += (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs + rhs)
    }

    public static func -= (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs - rhs)
    }

    public static func *= (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs * rhs)
    }

    public static func /= (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs / rhs)
    }

    public mutating func negate() {
        self = Self(-self)
    }
}

extension SQL.Query.Expression where QueryValue: BinaryInteger {
    public static func % (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue?> {
        SQL.Query.Binary(lhs: lhs, operator: "%", rhs: rhs)
    }

    public static func & (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "&", rhs: rhs)
    }

    public static func | (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "|", rhs: rhs)
    }

    public static func << (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "<<", rhs: rhs)
    }

    public static func >> (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: ">>", rhs: rhs)
    }

    public static prefix func ~ (expression: Self) -> some SQL.Query.Expression<QueryValue> {
        UnaryOperator(operator: "~", base: expression, separator: "")
    }
}

@_documentation(visibility: private)
public prefix func ~ <QueryValue: BinaryInteger>(
    expression: some SQL.Query.Expression<QueryValue>
) -> some SQL.Query.Expression<QueryValue> {
    SQL.Expression<QueryValue>(UnaryOperator(operator: "~", base: expression, separator: ""))
}

extension SQL.Expression where QueryValue: BinaryInteger {
    public static func &= (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs & rhs)
    }

    public static func |= (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs | rhs)
    }

    public static func <<= (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs << rhs)
    }

    public static func >>= (lhs: inout Self, rhs: some SQL.Query.Expression<QueryValue>) {
        lhs = Self(lhs >> rhs)
    }
}

extension SQL.Query.Expression where QueryValue == String {
    public static func + (
        lhs: Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<QueryValue> {
        SQL.Query.Binary(lhs: lhs, operator: "||", rhs: rhs)
    }

    public func like(
        _ pattern: some StringProtocol,
        escape: Character? = nil
    ) -> some SQL.Query.Expression<Bool> {
        LikeOperator(string: self, pattern: "\(pattern)", escape: escape)
    }

    public func contains(literal: some StringProtocol) -> some SQL.Query.Expression<Bool> {
        let escaped = String(literal)
            .replacing("\\", with: "\\\\")
            .replacing("%", with: "\\%")
            .replacing("_", with: "\\_")
        return like("%\(escaped)%", escape: "\\")
    }
}

extension SQL.Expression<String> {
    public static func += (
        lhs: inout Self,
        rhs: some SQL.Query.Expression<QueryValue>
    ) {
        lhs = Self(lhs + rhs)
    }

    public mutating func append(_ other: some SQL.Query.Expression<QueryValue>) {
        self += other
    }

    public mutating func append(contentsOf other: some SQL.Query.Expression<QueryValue>) {
        self += other
    }
}

extension SQL.Query.Expression where QueryValue: SQL.Query.Expression {
    /// Whether the value is one of `expression`'s elements. With no elements it is false, rendered as `(1 = 0)`:
    /// SQL has no empty list, and PostgreSQL refuses `IN ()`.
    public func `in`<S: Swift.Sequence>(_ expression: S) -> some SQL.Query.Expression<Bool>
    where S.Element: SQL.Query.Expression<QueryValue> {
        Membership(lhs: self, negated: false, elements: Array(expression))
    }

    /// Whether the value is none of `expression`'s elements. With no elements it is true, rendered as `(1 = 1)`.
    public func not<S: Swift.Sequence>(in expression: S) -> some SQL.Query.Expression<Bool>
    where S.Element: SQL.Query.Expression<QueryValue> {
        Membership(lhs: self, negated: true, elements: Array(expression))
    }

    @available(*, deprecated, renamed: "not(in:)")
    public func notIn<S: Swift.Sequence>(_ expression: S) -> some SQL.Query.Expression<Bool>
    where S.Element: SQL.Query.Expression<QueryValue> {
        not(in: expression)
    }

    public func `in`(_ query: some SQL.Statement<QueryValue>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(
            lhs: self,
            operator: "IN",
            rhs: SQL.Expression("\(query.query)", as: Void.self)
        )
    }

    public func not(in query: some SQL.Statement<QueryValue>) -> some SQL.Query.Expression<Bool> {
        SQL.Query.Binary(
            lhs: self,
            operator: "NOT IN",
            rhs: SQL.Expression("\(query.query)", as: Void.self)
        )
    }

    @available(*, deprecated, renamed: "not(in:)")
    public func notIn(_ query: some SQL.Statement<QueryValue>) -> some SQL.Query.Expression<Bool> {
        not(in: query)
    }

    public func between(
        _ lowerBound: some SQL.Query.Expression<QueryValue>,
        and upperBound: some SQL.Query.Expression<QueryValue>
    ) -> some SQL.Query.Expression<Bool> {
        SQL.Expression("\(self) BETWEEN \(lowerBound) AND \(upperBound)")
    }
}

extension SQL.Query.Partial {
    public func exists() -> some SQL.Query.Expression<Bool> {
        SQL.Expression("EXISTS \(self.queryFragment)")
    }
}

extension SQL.Table {
    public static func exists() -> some SQL.Query.Expression<Bool> {
        all.exists()
    }
}

private struct UnaryOperator<QueryValue>: SQL.Query.Expression {
    let `operator`: ISO.`9075`.Fragment
    let base: ISO.`9075`.Fragment
    let separator: ISO.`9075`.Fragment

    init(operator: ISO.`9075`.Fragment, base: some SQL.Query.Expression, separator: ISO.`9075`.Fragment = " ") {
        self.operator = `operator`
        self.base = base.queryFragment
        self.separator = separator
    }
}

extension SQL.Query {
    public struct Binary<QueryValue>: SQL.Query.Expression {
        let lhs: ISO.`9075`.Fragment
        let `operator`: ISO.`9075`.Fragment
        let rhs: ISO.`9075`.Fragment

        public init(
            lhs: some SQL.Query.Expression,
            operator: ISO.`9075`.Fragment,
            rhs: some SQL.Query.Expression
        ) {
            self.lhs = lhs.queryFragment
            self.operator = `operator`
            self.rhs = rhs.queryFragment
        }
    }
}

extension SQL.Query.Binary {
    public var queryFragment: ISO.`9075`.Fragment {
        "(\(lhs)) \(`operator`) (\(rhs))"
    }
}

private struct LikeOperator<
    LHS: SQL.Query.Expression<String>,
    RHS: SQL.Query.Expression<String>
>: SQL.Query.Expression {
    let string: LHS
    let pattern: RHS
    let escape: Character?
}

extension Sequence where Element: SQL.Query.Expression, Element.QueryValue: SQL.Query.Expression {
    fileprivate typealias Expression = _SequenceExpression<Self>
}

/// `lhs IN (…)` or `lhs NOT IN (…)` over a list of values, which renders as a constant when the list is empty.
private struct Membership: SQL.Query.Expression {

    let queryFragment: ISO.`9075`.Fragment

    init<Element: SQL.Query.Expression>(lhs: some SQL.Query.Expression, negated: Bool, elements: [Element])
    where Element.QueryValue: SQL.Query.Expression {
        guard !elements.isEmpty else {
            queryFragment = negated ? "(1 = 1)" : "(1 = 0)"
            return
        }
        queryFragment =
            SQL.Query.Binary<Bool>(
                lhs: lhs,
                operator: negated ? "NOT IN" : "IN",
                rhs: [Element].Expression(elements: elements)
            ).queryFragment
    }
}

private struct _SequenceExpression<S: Swift.Sequence>: SQL.Query.Expression
where S.Element: SQL.Query.Expression, S.Element.QueryValue: SQL.Query.Expression {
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

extension Membership {
    typealias QueryValue = Bool
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Binary")
    public typealias BinaryOperator<QueryValue> = SQL.Query.Binary<QueryValue>
}
