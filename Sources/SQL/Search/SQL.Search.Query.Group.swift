extension SQL.Search.Query {
    public struct Group: Sendable, Hashable {
        public let words: [String]

        public init(words: [String]) {
            precondition(!words.isEmpty, "a group of a search needs a word")
            self.words = words
        }
    }
}
