public import ISO_9075_Foundation

extension SQL {
    public struct With<Base: SQL.Statement>: SQL.Statement, Sendable {
        public typealias QueryValue = Base.QueryValue
        public typealias From = Never

        var ctes: [SQL.CommonTableExpressionClause]
        var statement: ISO.`9075`.Fragment
        var hasUpsertParsingAmbiguity: Bool

        @_disfavoredOverload
        public init(
            @SQL.CommonTableExpressionBuilder _ ctes: () -> [SQL.CommonTableExpressionClause],
            query statement: () -> Base
        ) {
            self.ctes = ctes()
            let statement = statement()
            self.statement = statement.query
            hasUpsertParsingAmbiguity = statement._hasUpsertParsingAmbiguity
        }

        public init<S: SQL.SelectStatement, each J: SQL.Table>(
            @SQL.CommonTableExpressionBuilder _ ctes: () -> [SQL.CommonTableExpressionClause],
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

        @_disfavoredOverload
        public init<S: SQL.SelectStatement>(
            @SQL.CommonTableExpressionBuilder _ ctes: () -> [SQL.CommonTableExpressionClause],
            query statement: () -> S
        )
        where
            S.QueryValue == (),
            S.Joins == (),
            Base == SQL.Select<S.From, S.From, ()>
        {
            self.ctes = ctes()
            let statement = statement()
            self.statement = statement.query
            hasUpsertParsingAmbiguity = statement._hasUpsertParsingAmbiguity
        }

        public var _hasUpsertParsingAmbiguity: Bool { hasUpsertParsingAmbiguity }

        public var query: ISO.`9075`.Fragment {
            guard !statement.isEmpty else { return "" }
            let cteFragments = ctes.compactMap(\.queryFragment.presence)
            guard !cteFragments.isEmpty else { return "" }
            var query: ISO.`9075`.Fragment = "WITH "
            query.append(
                "\(cteFragments.joined(separator: ", "))\(.newlineOrSpace)\(statement)"
            )
            return query
        }
    }
}

extension SQL.With: SQL.PartialSelectStatement where Base: SQL.PartialSelectStatement {}

extension ISO.`9075`.Fragment {
    fileprivate var presence: Self? { isEmpty ? nil : self }
}

extension SQL {
    public struct CommonTableExpressionClause: SQL.QueryExpression, Sendable {
        public typealias QueryValue = ()
        let tableName: ISO.`9075`.Fragment
        let select: ISO.`9075`.Fragment
        let materialization: Materialization?

        init(tableName: ISO.`9075`.Fragment, select: ISO.`9075`.Fragment, materialization: Materialization? = nil) {
            self.tableName = tableName
            self.select = select
            self.materialization = materialization
        }

        public var queryFragment: ISO.`9075`.Fragment {
            guard !select.isEmpty else { return "" }
            return "\(tableName) AS \(materialization?.queryFragment ?? "")(\(.newline)\(select.indented())\(.newline))"
        }
    }
}

extension SQL.CommonTableExpressionClause {
    public enum Materialization: Hashable, Sendable {
        case materialized
        case notMaterialized

        var queryFragment: ISO.`9075`.Fragment {
            switch self {
            case .materialized: "MATERIALIZED "
            case .notMaterialized: "NOT MATERIALIZED "
            }
        }
    }
}

extension SQL.PartialSelectStatement where QueryValue: SQL.Table {
    public func materialized(_ materialization: SQL.CommonTableExpressionClause.Materialization = .materialized) -> SQL.CommonTableExpressionClause {
        SQL.CommonTableExpressionClause(tableName: "\(QueryValue.self)", select: query, materialization: materialization)
    }
}

extension SQL {
    @resultBuilder
    public enum CommonTableExpressionBuilder {
        public static func buildExpression<CTETable: SQL.Table>(
            _ expression: some SQL.PartialSelectStatement<CTETable>
        ) -> SQL.CommonTableExpressionClause {
            SQL.CommonTableExpressionClause(tableName: "\(CTETable.self)", select: expression.query)
        }

        public static func buildExpression(
            _ expression: SQL.CommonTableExpressionClause
        ) -> SQL.CommonTableExpressionClause {
            expression
        }

        public static func buildBlock(
            _ component: SQL.CommonTableExpressionClause
        ) -> [SQL.CommonTableExpressionClause] {
            [component]
        }

        public static func buildPartialBlock(
            first: SQL.CommonTableExpressionClause
        ) -> [SQL.CommonTableExpressionClause] {
            [first]
        }

        public static func buildPartialBlock(
            accumulated: [SQL.CommonTableExpressionClause],
            next: SQL.CommonTableExpressionClause
        ) -> [SQL.CommonTableExpressionClause] {
            accumulated + [next]
        }
    }
}
