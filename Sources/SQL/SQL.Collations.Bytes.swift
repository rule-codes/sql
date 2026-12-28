public import ISO_9075_2

extension SQL.Collations {
    public struct Bytes: SQL.Collation, Sendable {
        public init() {}
    }
}

extension SQL.Collations.Bytes {
    public var name: String { ISO.`9075`.`2`.Keyword.codePointCollation.standard }

    public var fragment: ISO.`9075`.`2`.Fragment { "\(ISO.`9075`.`2`.Keyword.codePointCollation)" }
}

extension SQL.Collation where Self == SQL.Collations.Bytes {
    public static var bytes: Self { Self() }
}

extension SQL.Collations.Bytes: Swift.Equatable {}
extension SQL.Collations.Bytes: Swift.Hashable {}
