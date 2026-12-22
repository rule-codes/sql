import ISO_9075

extension Never {
    public struct Selection: SQL.Selection {
        package init() {}
    }
}

extension Never.Selection: Swift.Sendable {}
extension Never.Selection: Swift.Equatable {}
extension Never.Selection: Swift.Hashable {}
