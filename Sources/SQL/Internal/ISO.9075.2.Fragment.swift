public import ISO_9075_2
import Standard_Library_Extensions

extension ISO.`9075`.`2`.Fragment {
    public static var newline: Self { "\n" }

    public func indented() -> Self {
        var indented: [Segment] = []
        indented.reserveCapacity(segments.count + 1)
        indented.append(.sql("  "))
        for segment in segments {
            switch segment {
            case .sql(let sql) where sql.utf8.contains(UInt8(ascii: "\n")):
                indented.append(.sql(sql.replacing("\n", with: "\n  ")))

            case .sql, .value, .identifier, .keyword:
                indented.append(segment)
            }
        }
        return Self(segments: indented)
    }
}

extension ISO.`9075`.`2`.Fragment {
    mutating func append(sql: String) {
        segments.append(.sql(sql))
    }

    mutating func append(_ fragments: [Self], separator: String) {
        for (index, fragment) in fragments.enumerated() {
            if index > 0 { append(sql: separator) }
            append(fragment)
        }
    }
}
