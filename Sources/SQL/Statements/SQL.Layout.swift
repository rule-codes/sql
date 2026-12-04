import ISO_9075_Foundation

extension SQL {
    public struct Layout: Sendable {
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

extension SQL.Layout {

    package static func elements<each V: SQL.Query.Representable>(for types: repeat (each V).Type) -> [SQL.Layout] {
        var elements: [SQL.Layout] = []
        var offset = 0
        for type in repeat each types {
            func append<T: SQL.Query.Representable>(_: T.Type) {
                let alignment = MemoryLayout<T>.alignment
                offset = (offset + alignment - 1) / alignment * alignment
                elements.append(SQL.Layout(offset: offset, columns: T._valuesColumns, fieldOffsets: T._valuesFieldOffsets))
                offset += MemoryLayout<T>.size
            }
            append(type)
        }
        return elements
    }
}

extension SQL.Query.Representable {
    public static var _valuesColumns: [SQL.Layout.Column] {
        [SQL.Layout.Column(name: nil, decoding: { Self.queryFragment(decoding: $0) })]
    }

    public static var _valuesFieldOffsets: [Int] { [] }

    public static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Int? { nil }
}

extension [SQL.Layout] {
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
    public static var _valuesColumns: [SQL.Layout.Column] {
        TableColumns.allColumns.map { SQL.Layout.Column(name: $0.name, decoding: $0.decoding) }
    }

    public static var _valuesFieldOffsets: [Int] {
        TableColumns.allColumns.map { $0.fieldOffset ?? 0 }
    }

    public static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Int? {
        TableColumns.allColumns.firstIndex { $0.keyPath == keyPath }
    }

    static var valuesElement: SQL.Layout {
        SQL.Layout(offset: 0, columns: _valuesColumns, fieldOffsets: _valuesFieldOffsets)
    }

    static var writableValuesElement: SQL.Layout {
        SQL.Layout(
            offset: 0,
            columns: TableColumns.writableColumns.map { SQL.Layout.Column(name: $0.name, decoding: $0.decoding) }
        )
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Layout")
    public typealias ValuesElement = SQL.Layout
}
