import ISO_9075_2

extension SQL.Layout {
    public struct Column: Sendable {
        package let name: String?
        let type: any SQL.Query.Representable.Type
    }
}

extension SQL.Layout.Column {
    func decoding(_ fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        type.fragment(decoding: fragment)
    }
}
