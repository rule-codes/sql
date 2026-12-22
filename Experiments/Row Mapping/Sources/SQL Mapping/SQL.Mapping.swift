public import Optic
public import SQL

extension SQL {
    public struct Mapping<Record: SQL.Table, Value> {
        public let partial: Optic<Record, Record, Value, Value>.Isomorphism.Partial<SQL.Unreadable, Never>

        public init<each Column, each Property>(
            _ record: @escaping (repeat each Column) -> Record,
            _ value: @escaping (repeat each Property) -> Value,
            @Builder fields: () -> (repeat Field<each Column, each Property>)
        ) {
            let fields = fields()
            self.partial = .init(
                forward: { (row: Record) throws(SQL.Unreadable) -> Value in value(repeat try (each fields).read(row)) },
                backward: { whole in record(repeat (each fields).write(whole)) }
            )
        }
    }
}

extension SQL.Mapping {
    @resultBuilder
    public enum Builder {
        public static func buildExpression<Column, Property>(_ field: Field<Column, Property>) -> Field<Column, Property> { field }

        public static func buildBlock<each Column, each Property>(
            _ field: repeat Field<each Column, each Property>
        ) -> (repeat Field<each Column, each Property>) { (repeat each field) }
    }
}
