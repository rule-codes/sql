extension SQL.Search.Snippet {
    public struct Run: Sendable, Hashable {
        public let text: String
        public let highlighted: Bool

        public init(text: String, highlighted: Bool) {
            self.text = text
            self.highlighted = highlighted
        }
    }
}
