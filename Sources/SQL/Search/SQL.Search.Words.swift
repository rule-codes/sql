extension SQL.Search {
    public struct Words: Sendable, Hashable {
        public let words: [String]

        public init?(_ typed: some StringProtocol) {
            var words: [String] = []
            for word in Self.normalized(typed.prefix(SQL.Search.Query.longest)) where words.count < Self.most && !words.contains(word) {
                words.append(word)
            }
            guard !words.isEmpty else { return nil }
            self.words = words
        }
    }
}

extension SQL.Search.Words {
    public static let most = 16

    static func normalized(_ text: some StringProtocol) -> [String] {
        text.lowercased().split(whereSeparator: \.isWhitespace).compactMap { token in
            let word = SQL.Search.Query.word(token)
            return word.isEmpty ? nil : word
        }
    }
}
