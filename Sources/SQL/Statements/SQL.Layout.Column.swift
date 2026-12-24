public import ISO_9075_2

extension SQL.Layout {
    public struct Column: Sendable {
        package let name: String?
        package let decoding: @Sendable (ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment

        package init(name: String?, decoding: @escaping @Sendable (ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment) {
            self.name = name
            self.decoding = decoding
        }
    }
}
