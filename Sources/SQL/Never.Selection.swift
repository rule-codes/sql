import ISO_9075

extension Never {
    public struct Selection: SQL.Selection {
    }
}

extension Never.Selection: Swift.Sendable {}
extension Never.Selection: Swift.Equatable {}
extension Never.Selection: Swift.Hashable {}
