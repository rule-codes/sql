internal import Cardinal

extension SQL {
    public struct Paged<Row, Start> {
        public let rows: [Row]
        public let next: Start?

        public init(rows: [Row], next: Start?) {
            self.rows = rows
            self.next = next
        }
    }
}

extension SQL.Paged {
    public var page: SQL.Page<Row> {
        SQL.Page(rows: rows, more: next != nil)
    }
}

extension SQL.Paged {
    init(reading rows: [(row: Row, start: Start)], limit: Cardinal) {
        let bound = Swift.Int(clamping: limit)
        let kept = rows.prefix(bound)
        self.init(rows: kept.map(\.row), next: rows.count > bound ? kept.last?.start : nil)
    }
}

extension SQL.Paged: Swift.Sendable where Row: Swift.Sendable, Start: Swift.Sendable {}
extension SQL.Paged: Swift.Equatable where Row: Swift.Equatable, Start: Swift.Equatable {}
extension SQL.Paged: Swift.Hashable where Row: Swift.Hashable, Start: Swift.Hashable {}
