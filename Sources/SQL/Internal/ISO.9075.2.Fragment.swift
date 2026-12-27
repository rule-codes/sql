public import ISO_9075_2
import Standard_Library_Extensions

extension ISO.`9075`.`2`.Fragment {
    public static var newline: Self { "\n" }

    public func indented() -> Self {
        var indented = Self()
        indented.segments.reserveCapacity(segments.count + 1)
        indented.append(indenting: self)
        return indented
    }

    func parenthesized() -> Self {
        var parenthesized = Self()
        parenthesized.append(parenthesizing: self)
        return parenthesized
    }
}

extension ISO.`9075`.`2`.Fragment {
    init<Element>(listing elements: [Element], _ fragment: (Element) -> Self) {
        guard elements.count > 1 else {
            self = elements.first.map(fragment) ?? Self()
            return
        }
        self.init()
        segments.reserveCapacity(2 * elements.count)
        for index in elements.indices {
            if index > 0 { append(sql: ", ") }
            append(fragment(elements[index]))
        }
    }
}

extension ISO.`9075`.`2`.Fragment {
    mutating func append(sql: String) {
        segments.append(.sql(sql))
    }

    mutating func append(quote name: String) {
        append(sql: ISO.`9075`.`2`.Identifier(name).delimited)
    }

    mutating func append(alias name: String) {
        append(sql: " AS ")
        append(quote: name)
    }

    mutating func append(target table: SQL.Primary) {
        if let schema = table.schema {
            append(quote: schema)
            append(sql: ".")
        }
        append(quote: table.name)
        if let correlation = table.correlation { append(alias: correlation) }
    }

    mutating func append(names: [String]) {
        append(sql: "(")
        for (index, name) in names.enumerated() {
            if index > 0 { append(sql: ", ") }
            append(quote: name)
        }
        append(sql: ")")
    }

    mutating func append(rows: [[Self]]) {
        for (index, row) in rows.enumerated() {
            append(sql: index == 0 ? "(" : ", (")
            append(row, separator: ", ")
            append(sql: ")")
        }
    }

    mutating func reserve(joining fragments: [Self], beside others: Int) {
        segments.reserveCapacity(fragments.reduce(others) { $0 &+ $1.segments.count &+ 1 })
    }

    mutating func append(_ fragments: [Self], separator: String) {
        for (index, fragment) in fragments.enumerated() {
            if index > 0 { append(sql: separator) }
            append(fragment)
        }
    }

    mutating func append(clause keyword: String, listing fragments: [Self]) {
        guard !fragments.isEmpty else { return }
        append(sql: keyword)
        append(fragments, separator: ", ")
    }

    mutating func append(clause keyword: String, requiring conditions: [Self]) {
        guard !conditions.isEmpty else { return }
        append(sql: keyword)
        append(sql: "(")
        append(conditions, separator: ") AND (")
        append(sql: ")")
    }

    mutating func append(parenthesizing fragment: Self) {
        segments.reserveCapacity(segments.count + fragment.segments.count + 3)
        append(sql: "(\n")
        append(indenting: fragment)
        append(sql: "\n)")
    }

    private mutating func append(indenting fragment: Self) {
        append(sql: "  ")
        for segment in fragment.segments {
            switch segment {
            case .sql(let sql) where sql.utf8.contains(UInt8(ascii: "\n")):
                append(sql: sql.swapping("\n", for: "\n  "))

            case .sql, .value, .identifier, .keyword:
                segments.append(segment)
            }
        }
    }
}
