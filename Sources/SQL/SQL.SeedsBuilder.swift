public import ISO_9075_Foundation

extension SQL {
    @resultBuilder
    public enum SeedsBuilder {
        public static func buildArray(_ components: [[SQL.Seed]]) -> [SQL.Seed] {
            components.flatMap(\.self)
        }

        public static func buildBlock(_ components: [SQL.Seed]) -> [SQL.Seed] {
            components
        }

        public static func buildEither(first component: [SQL.Seed]) -> [SQL.Seed] {
            component
        }

        public static func buildEither(second component: [SQL.Seed]) -> [SQL.Seed] {
            component
        }

        public static func buildExpression<T: SQL.Table>(_ expression: T) -> [SQL.Seed] {
            [SQL.Seed(expression)]
        }

        public static func buildExpression<T: SQL.TableDraft>(_ expression: T) -> [SQL.Seed] {
            [SQL.Seed(draft: expression)]
        }

        public static func buildExpression<T: SQL.Table>(_ expression: [T]) -> [SQL.Seed] {
            expression.map(SQL.Seed.init)
        }

        public static func buildExpression<T: SQL.TableDraft>(_ expression: [T]) -> [SQL.Seed] {
            expression.map { SQL.Seed(draft: $0) }
        }

        public static func buildExpression<T: SQL.TableDraft>(_ expression: T) -> [SQL.Seed]
        where T.SourceTable: SQL.PrimaryKeyedTable {
            [SQL.Seed(draft: expression, primaryKeys: Set(T.SourceTable.columns.primaryKey._names))]
        }

        public static func buildExpression<T: SQL.TableDraft>(_ expression: [T]) -> [SQL.Seed]
        where T.SourceTable: SQL.PrimaryKeyedTable {
            let primaryKeys = Set(T.SourceTable.columns.primaryKey._names)
            return expression.map { SQL.Seed(draft: $0, primaryKeys: primaryKeys) }
        }

        public static func buildLimitedAvailability(_ component: [SQL.Seed]) -> [SQL.Seed] {
            component
        }

        public static func buildOptional(_ component: [SQL.Seed]?) -> [SQL.Seed] {
            component ?? []
        }

        public static func buildPartialBlock(first: [SQL.Seed]) -> [SQL.Seed] {
            first
        }

        public static func buildPartialBlock(accumulated: [SQL.Seed], next: [SQL.Seed]) -> [SQL.Seed] {
            accumulated + next
        }
    }
}
