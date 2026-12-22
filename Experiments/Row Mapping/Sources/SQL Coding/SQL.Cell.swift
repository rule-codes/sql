public import Coder
import Either
public import Optic
public import SQL
public import SQL_Mapping

extension SQL {
    public struct Cell<Record: SQL.Table, Column, Property>: Coding {
        let column: KeyPath<Record, Column>
        let read: (Column) throws(SQL.Unreadable) -> Property
        let write: (Property) -> Column

        public init<Reason: Swift.Error>(
            _ column: KeyPath<Record, Column>,
            _ conversion: Optic<Column, Column, Property, Property>.Isomorphism.Partial<Reason, Never>
        ) {
            self.column = column
            self.read = { stored throws(SQL.Unreadable) in
                do throws(Reason) { return try conversion.forward(stored) } catch { throw .init(column, stored) }
            }
            self.write = conversion.backward
        }

        public init(_ column: KeyPath<Record, Column>) where Column == Property {
            self.column = column
            self.read = { stored throws(SQL.Unreadable) in stored }
            self.write = { $0 }
        }

        public init(_ column: KeyPath<Record, Column>, as _: Property.Type) where Property: RawRepresentable, Property.RawValue == Column {
            self.column = column
            let raw = Property.prisms.rawValue
            self.read = { stored throws(SQL.Unreadable) in
                switch raw.match(stored) {
                case .left(let stored): throw .init(column, stored)
                case .right(let property): return property
                }
            }
            self.write = { raw.embed($0) }
        }

        public func parse(_ input: inout Record) throws(SQL.Unreadable) -> Property { try read(input[keyPath: column]) }

        public func serialize(_ output: borrowing Property, into buffer: inout SQL.Partial<Record>) throws(SQL.Unreadable) {
            buffer.set(column, to: write(copy output))
        }
    }

    public struct Group<Content: Coding>: Coding where Content.Output: Copyable & Escapable {
        let content: Content

        public init<Input, Buffer>(@Coder::Coder.Builder<Input, Buffer> content: () -> Content)
        where Content.Input == Input, Content.Buffer == Buffer { self.content = content() }
    }
}

extension SQL.Group {

    public func parse(_ input: inout Content.Input) throws(Content.Failure) -> Content.Output { try content.parse(&input) }

    public func serialize(_ output: borrowing Content.Output, into buffer: inout Content.Buffer) throws(Content.Failure) {
        try content.serialize(output, into: &buffer)
    }
}
