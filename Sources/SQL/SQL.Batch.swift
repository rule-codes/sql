extension SQL {
    /// Batching utilities for bounded-size bulk SQL operations (e.g. 500-row inserts).
    public enum Batch {
        /// Default chunk size that stays safely below SQLite/PostgreSQL bind-parameter limits.
        public static let defaultChunkSize: Int = 500

        /// Invokes `body` on contiguous slices of `items`, each of at most `chunkSize` elements.
        public static func forEach<Element, Failure: Swift.Error>(
            _ items: [Element],
            chunkSize: Int = defaultChunkSize,
            _ body: (ArraySlice<Element>) throws(Failure) -> Void
        ) throws(Failure) {
            guard !items.isEmpty else { return }
            let step = max(1, chunkSize)
            var start = items.startIndex
            while start < items.endIndex {
                let end = min(start + step, items.endIndex)
                try body(items[start..<end])
                start = end
            }
        }
    }
}
