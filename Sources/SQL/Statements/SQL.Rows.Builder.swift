import ISO_9075_Foundation

extension SQL.Rows {
    @resultBuilder
    public enum Builder {
        public static func buildExpression(_ expression: [Value]) -> SQL.Rows<Value>
        where Value: SQL.Table {
            SQL.Rows(rows: _writableRows(expression), elements: [Value.writableValuesElement])
        }

        @_disfavoredOverload
        public static func buildExpression(_ expression: [Value.Draft]) -> SQL.Rows<Value>
        where Value: SQL.Table, Value.Draft: SQL.Draft {
            SQL.Rows(rows: _writableRows(expression), elements: [Value.Draft.writableValuesElement])
        }

        public static func buildExpression(_ expression: [Value.Draft]) -> SQL.Rows<Value>
        where Value: SQL.Keyed.Table, Value.Draft: SQL.Draft {
            SQL.Rows(
                rows: _writableRows(expression, primaryKeys: Set(Value.columns.primaryKey._names)),
                elements: [Value.Draft.writableValuesElement]
            )
        }

        @_disfavoredOverload
        public static func buildExpression<V: SQL.Query.Expression>(
            _ expression: [V]
        ) -> SQL.Rows<Value>
        where
            Value == V.QueryValue,
            V.QueryValue: SQL.Query.Representable & SQL.Query.Bindable
        {
            SQL.Rows(
                rows: expression.map { [$0.queryFragment] },
                elements: SQL.Layout.elements(for: Value.self)
            )
        }

        @_disfavoredOverload
        public static func buildExpression(
            _ expression: [Value.QueryOutput]
        ) -> SQL.Rows<Value>
        where Value: SQL.Query.Representable & SQL.Query.Bindable {
            SQL.Rows(
                rows: expression.map { [Value(queryOutput: $0).queryFragment] },
                elements: SQL.Layout.elements(for: Value.self)
            )
        }

        public static func buildExpression(_ expression: Value) -> SQL.Rows<Value>
        where Value: SQL.Table {
            buildExpression([expression])
        }

        public static func buildExpression(_ expression: Value.Draft) -> SQL.Rows<Value>
        where Value: SQL.Table, Value.Draft: SQL.Draft {
            buildExpression([expression])
        }

        public static func buildExpression(_ expression: Value.Draft) -> SQL.Rows<Value>
        where Value: SQL.Keyed.Table, Value.Draft: SQL.Draft {
            buildExpression([expression])
        }

        @_disfavoredOverload
        public static func buildExpression<V: SQL.Query.Expression>(
            _ expression: V
        ) -> SQL.Rows<Value>
        where
            Value == V.QueryValue,
            V.QueryValue: SQL.Query.Representable & SQL.Query.Bindable
        {
            buildExpression([expression])
        }

        public static func buildExpression(
            _ expression: Value.QueryOutput
        ) -> SQL.Rows<Value>
        where Value: SQL.Query.Representable & SQL.Query.Bindable {
            buildExpression([expression])
        }

        @_disfavoredOverload
        public static func buildExpression<each V: SQL.Query.Expression>(
            _ expression: (repeat each V)
        ) -> SQL.Rows<Value>
        where
            Value == (repeat (each V).QueryValue),
            repeat (each V).QueryValue: SQL.Query.Representable
        {
            var valueFragment: [ISO.`9075`.Fragment] = []
            for column in repeat each expression {
                valueFragment.append(column.queryFragment)
            }
            return SQL.Rows(
                rows: [valueFragment],
                elements: SQL.Layout.elements(for: repeat ((each V).QueryValue).self)
            )
        }

        public static func buildExpression<each V: SQL.Query.Representable & SQL.Query.Bindable>(
            _ expression: (repeat (each V).QueryOutput)
        ) -> SQL.Rows<Value>
        where Value == (repeat each V) {
            var valueFragment: [ISO.`9075`.Fragment] = []
            for (columnType, column) in repeat ((each V).self, each expression) {
                valueFragment.append(columnType.init(queryOutput: column).queryFragment)
            }
            return SQL.Rows(
                rows: [valueFragment],
                elements: SQL.Layout.elements(for: repeat (each V).self)
            )
        }

        public static func buildExpression(
            _ expression: Value.Selection
        ) -> SQL.Rows<Value>
        where Value: SQL.Table {
            SQL.Rows(
                rows: [expression.all],
                elements: [Value.valuesElement]
            )
        }

        public static func buildExpression(
            _ expression: some SQL.Selection<Value>
        ) -> SQL.Rows<Value>
        where Value: SQL.Table {
            SQL.Rows(
                rows: [expression.all],
                elements: [Value.valuesElement]
            )
        }

        public static func buildArray(_ components: [SQL.Rows<Value>]) -> SQL.Rows<Value> {
            var rows = SQL.Rows<Value>(rows: [])
            rows.rows.reserveCapacity(components.reduce(0) { $0 + $1.rows.count })
            for component in components {
                rows.append(component)
            }
            return rows
        }

        public static func buildBlock(_ components: SQL.Rows<Value>) -> SQL.Rows<Value> {
            components
        }

        public static func buildEither(first component: SQL.Rows<Value>) -> SQL.Rows<Value> {
            component
        }

        public static func buildEither(second component: SQL.Rows<Value>) -> SQL.Rows<Value> {
            component
        }

        public static func buildLimitedAvailability(_ component: SQL.Rows<Value>) -> SQL.Rows<Value> {
            component
        }

        public static func buildOptional(_ component: SQL.Rows<Value>?) -> SQL.Rows<Value> {
            component ?? SQL.Rows(rows: [])
        }

        public static func buildPartialBlock(first: SQL.Rows<Value>) -> SQL.Rows<Value> {
            first
        }

        public static func buildPartialBlock(
            accumulated: SQL.Rows<Value>,
            next: SQL.Rows<Value>
        ) -> SQL.Rows<Value> {
            var rows = accumulated
            rows.append(next)
            return rows
        }
    }
}
