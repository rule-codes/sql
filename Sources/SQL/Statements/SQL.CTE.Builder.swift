import ISO_9075_Foundation

extension SQL.CTE {
    @resultBuilder
    public enum Builder {
        public static func buildExpression<CTETable: SQL.Table>(
            _ expression: some SQL.Query.Partial<CTETable>
        ) -> SQL.CTE {
            SQL.CTE(tableName: "\(CTETable.self)", select: expression.query)
        }

        public static func buildExpression(
            _ expression: SQL.CTE
        ) -> SQL.CTE {
            expression
        }

        public static func buildBlock(
            _ component: SQL.CTE
        ) -> [SQL.CTE] {
            [component]
        }

        public static func buildPartialBlock(
            first: SQL.CTE
        ) -> [SQL.CTE] {
            [first]
        }

        public static func buildPartialBlock(
            accumulated: [SQL.CTE],
            next: SQL.CTE
        ) -> [SQL.CTE] {
            accumulated + [next]
        }
    }
}
