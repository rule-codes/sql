public import ISO_9075_Foundation

extension SQL {
    public struct ValuesElement: Sendable {
        package let offset: Int
        package let columns: [Column]
        let fieldOffsets: [Int]

        package init(offset: Int, columns: [Column], fieldOffsets: [Int] = []) {
            self.offset = offset
            self.columns = columns
            self.fieldOffsets = fieldOffsets
        }
    }
}

extension SQL.ValuesElement {

    package static func elements<each V: SQL.QueryRepresentable>(for types: repeat (each V).Type) -> [SQL.ValuesElement] {
        var elements: [SQL.ValuesElement] = []
        var offset = 0
        for type in repeat each types {
            func append<T: SQL.QueryRepresentable>(_: T.Type) {
                let alignment = MemoryLayout<T>.alignment
                offset = (offset + alignment - 1) / alignment * alignment
                elements.append(SQL.ValuesElement(offset: offset, columns: T._valuesColumns, fieldOffsets: T._valuesFieldOffsets))
                offset += MemoryLayout<T>.size
            }
            append(type)
        }
        return elements
    }
}

extension SQL.QueryRepresentable {
    public static var _valuesColumns: [SQL.ValuesElement.Column] {
        [SQL.ValuesElement.Column(name: nil, decoding: { Self.queryFragment(decoding: $0) })]
    }

    public static var _valuesFieldOffsets: [Int] { [] }

    public static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Int? { nil }
}

extension [SQL.ValuesElement] {
    func columnIndex<Value>(of keyPath: PartialKeyPath<Value>) -> Int? {
        guard let target = MemoryLayout<Value>.offset(of: keyPath) else { return nil }
        var position = 0
        for element in self {
            if element.columns.count == 1 {
                if element.offset == target { return position }
            } else if target >= element.offset,
                let field = element.fieldOffsets.firstIndex(of: target - element.offset),
                field < element.columns.count
            {
                return position + field
            }
            position += element.columns.count
        }
        return nil
    }
}

extension SQL.Table {
    public static var _valuesColumns: [SQL.ValuesElement.Column] {
        TableColumns.allColumns.map { SQL.ValuesElement.Column(name: $0.name, decoding: $0.decoding) }
    }

    public static var _valuesFieldOffsets: [Int] {
        TableColumns.allColumns.map { $0.fieldOffset ?? 0 }
    }

    public static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Int? {
        TableColumns.allColumns.firstIndex { $0.keyPath == keyPath }
    }

    static var valuesElement: SQL.ValuesElement {
        SQL.ValuesElement(offset: 0, columns: _valuesColumns, fieldOffsets: _valuesFieldOffsets)
    }

    static var writableValuesElement: SQL.ValuesElement {
        SQL.ValuesElement(
            offset: 0,
            columns: TableColumns.writableColumns.map { SQL.ValuesElement.Column(name: $0.name, decoding: $0.decoding) }
        )
    }
}
