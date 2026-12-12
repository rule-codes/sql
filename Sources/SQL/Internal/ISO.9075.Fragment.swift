public import ISO_9075

extension ISO.`9075`.Fragment {
    public static var newline: Self { "\n" }

    @available(*, deprecated, renamed: "newline")
    public static var newlineOrSpace: Self { newline }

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
