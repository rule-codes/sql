public import ISO_9075_Foundation

extension SQL {
    public struct ValuesRows<Value>: Sendable {
        package var rows: [[ISO.`9075`.Fragment]]
        package var elements: [SQL.ValuesElement]

        package init(rows: [[ISO.`9075`.Fragment]] = [], elements: [SQL.ValuesElement] = []) {
            self.rows = rows
            self.elements = elements
        }
    }
}

extension SQL.ValuesRows {
    package mutating func append(_ other: Self) {
        rows.append(contentsOf: other.rows)
        if elements.isEmpty {
            elements = other.elements
        }
    }
}
