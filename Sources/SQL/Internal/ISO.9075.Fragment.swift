public import ISO_9075_Foundation

extension ISO.`9075`.Fragment {
    public static var newline: Self { "\n" }

    @available(*, deprecated, renamed: "newline")
    public static var newlineOrSpace: Self { newline }

    public func indented() -> Self {
        Self(
            segments: [.sql("  ")]
                + segments.map { segment in
                    switch segment {
                    case .sql(let sql): .sql(sql.replacing("\n", with: "\n  "))
                    case .value, .identifier, .keyword: segment
                    }
                }
        )
    }
}
