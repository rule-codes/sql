extension SQL.Mapping {
    @resultBuilder
    public enum Builder {
        public static func buildExpression<Column, Property>(_ field: Field<Column, Property>) -> Field<Column, Property> { field }

        public static func buildBlock<each Column, each Property>(
            _ field: repeat Field<each Column, each Property>
        ) -> (repeat Field<each Column, each Property>) { (repeat each field) }
    }
}
