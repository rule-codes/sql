public import Cardinal

extension SQL {
    public struct Page<Row> {
        public let rows: [Row]
        public let more: Swift.Bool

        @inlinable
        public init(rows: [Row], more: Swift.Bool) {
            self.rows = rows
            self.more = more
        }
    }
}

extension SQL.Page: Swift.Sendable where Row: Swift.Sendable {}

extension SQL.Page: Swift.Equatable where Row: Swift.Equatable {}

extension SQL.Page {
    @usableFromInline
    init(reading rows: [Row], limit: Cardinal) {
        let bound = Swift.Int(clamping: limit)
        self.init(rows: Swift.Array(rows.prefix(bound)), more: rows.count > bound)
    }
}

extension SQL.Page: Swift.Hashable where Row: Swift.Hashable {}
