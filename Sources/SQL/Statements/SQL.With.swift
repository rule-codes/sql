public import ISO_9075_2

extension SQL {
    public struct With<Base: SQL.Statement>: SQL.Statement, Sendable {
        var ctes: [SQL.CTE]
        var statement: ISO.`9075`.`2`.Fragment
        var hasUpsertParsingAmbiguity: Bool

        @_disfavoredOverload
        public init(
            @SQL.CTE.Builder _ ctes: () -> [SQL.CTE],
            query statement: () -> Base
        ) {
            self.ctes = ctes()
            let statement = statement()
            self.statement = statement.query
            hasUpsertParsingAmbiguity = statement._hasUpsertParsingAmbiguity
        }

        public init<S: SQL.Query.Select, each J: SQL.Table>(
            @SQL.CTE.Builder _ ctes: () -> [SQL.CTE],
            query statement: () -> S
        )
        where
            S.QueryValue == (),
            S.Joins == (repeat each J),
            Base == SQL.Select<(S.From, repeat each J), S.From, (repeat each J)>
        {
            self.ctes = ctes()
            let statement = statement()
            self.statement = statement.query
            hasUpsertParsingAmbiguity = statement._hasUpsertParsingAmbiguity
        }
    }
}

extension SQL.With {
    public typealias QueryValue = Base.QueryValue

    public typealias From = Never

    public var _hasUpsertParsingAmbiguity: Bool { hasUpsertParsingAmbiguity }

    public var query: ISO.`9075`.`2`.Fragment {
        guard !statement.isEmpty else { return "" }
        let cteFragments = ctes.compactMap(\.fragment.presence)
        guard !cteFragments.isEmpty else { return "" }
        var query = ISO.`9075`.`2`.Fragment()
        query.append(sql: ctes.contains(where: \.isRecursive) ? "WITH RECURSIVE " : "WITH ")
        query.append(cteFragments, separator: ", ")
        query.append(sql: "\n")
        query.append(statement)
        return query
    }
}

extension SQL.With: SQL.Query.Partial where Base: SQL.Query.Partial {}

extension ISO.`9075`.`2`.Fragment {
    fileprivate var presence: Self? { isEmpty ? nil : self }
}

extension SQL.Query.Partial where QueryValue: SQL.Table {
    public func materialized(_ materialization: SQL.CTE.Materialization = .materialized) -> SQL.CTE {
        SQL.CTE(tableName: "\(QueryValue.self)", select: query, materialization: materialization)
    }
}

extension SQL.With: Swift.Equatable where Base: Swift.Equatable {}
extension SQL.With: Swift.Hashable where Base: Swift.Hashable {}
