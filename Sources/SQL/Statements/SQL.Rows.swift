public import ISO_9075_Foundation

extension SQL {
    public struct Rows<Value>: Sendable {
        package var rows: [[ISO.`9075`.Fragment]]
        package var elements: [SQL.Layout]

        package init(rows: [[ISO.`9075`.Fragment]] = [], elements: [SQL.Layout] = []) {
            self.rows = rows
            self.elements = elements
        }
    }
}

extension SQL.Rows {
    package mutating func append(_ other: Self) {
        rows.append(contentsOf: other.rows)
        if elements.isEmpty {
            elements = other.elements
        }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Rows")
    public typealias ValuesRows<Value> = SQL.Rows<Value>
}
