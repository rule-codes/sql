import Either
public import Optic

extension SQL.Mapping {
    public struct Field<Column, Property> {
        let read: (Record) throws(SQL.Unreadable) -> Property
        let property: KeyPath<Value, Property>
        let store: (Property) -> Column
    }
}

extension SQL.Mapping.Field {
    func write(_ value: Value) -> Column { store(value[keyPath: property]) }
}

extension SQL.Mapping.Field {
    public init<Reason: Swift.Error>(
        _ column: KeyPath<Record, Column>,
        _ property: KeyPath<Value, Property>,
        _ conversion: Optic<Column, Column, Property, Property>.Isomorphism.Partial<Reason, Never>
    ) {
        self.read = { row throws(SQL.Unreadable) in
            let stored = row[keyPath: column]
            do throws(Reason) { return try conversion.forward(stored) } catch { throw .init(column, stored) }
        }
        self.property = property
        self.store = conversion.backward
    }

    public init(_ column: KeyPath<Record, Column>, _ property: KeyPath<Value, Property>) where Column == Property {
        self.read = { row throws(SQL.Unreadable) in row[keyPath: column] }
        self.property = property
        self.store = { $0 }
    }

    public init(_ column: KeyPath<Record, Column>, _ property: KeyPath<Value, Property>)
    where Property: RawRepresentable, Property.RawValue == Column, Column: Swift::Equatable {
        let raw = Property.prisms.rawValue
        self.read = { row throws(SQL.Unreadable) in
            switch raw.match(row[keyPath: column]) {
            case .left(let stored): throw .init(column, stored)
            case .right(let property): return property
            }
        }
        self.property = property
        self.store = { raw.embed($0) }
    }
}

extension SQL.Mapping.Field {
    public func rows<Stored: SQL.Query.Bindable>(
        holding property: Property?,
        in column: SQL.Columns.Stored<Record, Stored>
    ) -> SQL.Where<Record> where Stored.QueryValue == Stored, Stored.QueryOutput == Column {
        Record.where { _ in if let property { column.eq(Stored(output: store(property))) } }
    }

    public func rows<Wrapped, Stored: SQL.Query.Bindable>(
        holding property: Wrapped?,
        in column: SQL.Columns.Stored<Record, Stored>
    ) -> SQL.Where<Record> where Stored.QueryValue == Stored, Stored.QueryOutput == Column, Property == Wrapped? {
        Record.where { _ in if let property { column.eq(Stored(output: store(property))) } }
    }
}

extension SQL.Unreadable {
    public init<Record: SQL.Table>(_ column: PartialKeyPath<Record>, _ stored: some Any) {
        self.init(
            table: Record.primary.name,
            column: Record.Definition.all.first { $0.keyPath == column }?.name ?? "\(column)",
            stored: "\(stored)"
        )
    }
}
