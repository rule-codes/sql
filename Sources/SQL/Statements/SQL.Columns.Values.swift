public import ISO_9075_2
import Ordinal

extension SQL.Columns {
    @dynamicMemberLookup
    public struct Values<Value>: SQL.Query.Expression, _SelectSource, Sendable {
        let columns: [ISO.`9075`.`2`.Fragment]
        let elements: [SQL.Layout]?

        package init(columns: [ISO.`9075`.`2`.Fragment], elements: [SQL.Layout]? = nil) {
            self.columns = columns
            self.elements = elements
        }
    }
}

extension SQL.Columns.Values where Value: SQL.Query.Representable {
    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Value, Member>
    ) -> SQL.Expression<Member> {
        column(
            at: Value._valuesColumnIndex(of: keyPath)
                ?? (elements ?? SQL.Layout.elements(for: Value.self)).columnIndex(of: keyPath),
            as: Member.self
        )
    }
}

extension SQL.Columns.Values {
    public typealias QueryValue = Value

    public var fragment: ISO.`9075`.`2`.Fragment {
        columns.joined(separator: ", ")
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Value, Member>
    ) -> SQL.Expression<Member> {
        column(at: elements?.columnIndex(of: keyPath), as: Member.self)
    }

    private func column<Member>(at position: Ordinal?, as _: Member.Type) -> SQL.Expression<Member> {
        guard let position, let index = Int(exactly: position), columns.indices.contains(index) else {
            preconditionFailure("Could not determine the column for the given key path")
        }
        return SQL.Expression(columns[index], as: Member.self)
    }
}
