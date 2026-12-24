import ISO_9075_2

extension Never {
    public struct Selection: SQL.Selection {
        package init() {}
    }
}

extension Never.Selection: Swift.Sendable {}
extension Never.Selection: Swift.Equatable {}
extension Never.Selection: Swift.Hashable {}
