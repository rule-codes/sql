public import ISO_9075_2

extension SQL {
    public struct Rows<Value>: Sendable {
        package var rows: [[ISO.`9075`.`2`.Fragment]]
        package var elements: [SQL.Layout]

        package init(rows: [[ISO.`9075`.`2`.Fragment]] = [], elements: [SQL.Layout] = []) {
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
