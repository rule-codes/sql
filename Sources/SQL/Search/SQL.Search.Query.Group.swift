extension SQL.Search.Query {
    public struct Group: Sendable, Hashable {
        public private(set) var words: [String]

        public init(_ word: String, _ others: [String] = []) {
            self.words = [word] + others
        }

        init?(any words: [String]) {
            guard !words.isEmpty else { return nil }
            self.words = words
        }
    }
}

extension SQL.Search.Query.Group {
    mutating func add(_ word: String) {
        words.append(word)
    }
}
