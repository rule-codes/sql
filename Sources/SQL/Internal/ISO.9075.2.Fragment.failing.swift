import ISO_9075_2

extension ISO.`9075`.`2`.Fragment {
    static func failing(_ reason: String) -> Self {
        Self(segments: [.value(.invalid(ISO.`9075`.`2`.Value.Failure(reason)))])
    }
}
