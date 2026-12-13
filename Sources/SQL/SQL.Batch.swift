public import Cardinal

extension SQL {
    public enum Batch {}
}

extension SQL.Batch {
    public static let defaultChunkSize: Cardinal = 500

    public static func forEach<Element, Failure: Swift.Error>(
        _ items: [Element],
        chunkSize: Cardinal = defaultChunkSize,
        _ body: (ArraySlice<Element>) throws(Failure) -> Void
    ) throws(Failure) {
        guard !items.isEmpty else { return }
        let step = max(1, Int(clamping: chunkSize))
        var start = items.startIndex
        while start < items.endIndex {
            let end = min(start + step, items.endIndex)
            try body(items[start..<end])
            start = end
        }
    }
}
