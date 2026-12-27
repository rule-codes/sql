import Cardinal
import ISO_9075_2
public import Ordinal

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
                offset = (offset &+ alignment &- 1) & (0 &- alignment)
                elements.append(SQL.Layout(offset: offset, columns: T._valuesColumns, fieldOffsets: T._valuesFieldOffsets))
                offset &+= MemoryLayout<T>.size
            }
            append(type)
        }
        return elements
    }
}

extension SQL.Query.Representable {
    public static var _valuesColumns: [SQL.Layout.Column] {
        [SQL.Layout.Column(name: nil, type: Self.self)]
    }

    public static var _valuesFieldOffsets: [Int] { [] }

    public static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Ordinal? { nil }
}

extension [SQL.Layout] {
    func columnIndex<Value>(of keyPath: PartialKeyPath<Value>) -> Ordinal? {
        guard let target = MemoryLayout<Value>.offset(of: keyPath) else { return nil }
        var position = Cardinal.zero
        for element in self {
            if element.columns.count == 1 {
                if element.offset == target { return Ordinal(position) }
            } else if target >= element.offset,
                let field = element.fieldOffsets.firstIndex(of: target &- element.offset),
                field < element.columns.count
            {
                #if hasFeature(Embedded)
                    guard element.fieldOffsets.lastIndex(of: target &- element.offset) == field else { return nil }
                #endif
                return Ordinal(position.add.saturating(Cardinal(UInt(bitPattern: field))))
            }
            position = position.add.saturating(Cardinal(UInt(bitPattern: element.columns.count)))
        }
        return nil
    }
}

extension SQL.Table {
    public static var _valuesColumns: [SQL.Layout.Column] {
        Definition.all.map { SQL.Layout.Column(name: $0.name, type: $0.type) }
    }

    public static var _valuesFieldOffsets: [Int] {
        #if hasFeature(Embedded)
            Definition.all.map { $0.fieldOffset ?? -1 }
        #else
            Definition.all.map { $0.fieldOffset ?? 0 }
        #endif
    }

    public static func _valuesColumnIndex(of keyPath: AnyKeyPath) -> Ordinal? {
        Definition.all.firstIndex { $0.keyPath == keyPath }.map { Ordinal(UInt(bitPattern: $0)) }
    }

    static var valuesElement: SQL.Layout {
        SQL.Layout(offset: 0, columns: _valuesColumns, fieldOffsets: _valuesFieldOffsets)
    }

    static func valuesElement(of columns: [SQL.Column<Self>]) -> SQL.Layout {
        SQL.Layout(offset: 0, columns: columns.map { SQL.Layout.Column(name: $0.name, type: $0.type) })
    }
}
