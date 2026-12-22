import Either
public import Optic
public import SQL

extension SQL.Mapping {
    public struct Field<Column, Property> {
        let read: (Record) throws(SQL.Unreadable) -> Property
        let write: (Value) -> Column
    }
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
        self.write = { conversion.backward($0[keyPath: property]) }
    }

    public init(_ column: KeyPath<Record, Column>, _ property: KeyPath<Value, Property>) where Column == Property {
        self.read = { row throws(SQL.Unreadable) in row[keyPath: column] }
        self.write = { $0[keyPath: property] }
    }

    public init(_ column: KeyPath<Record, Column>, _ property: KeyPath<Value, Property>)
    where Property: RawRepresentable, Property.RawValue == Column {
        let raw = Property.prisms.rawValue
        self.read = { row throws(SQL.Unreadable) in
            switch raw.match(row[keyPath: column]) {
            case .left(let stored): throw .init(column, stored)
            case .right(let property): return property
            }
        }
        self.write = { raw.embed($0[keyPath: property]) }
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
