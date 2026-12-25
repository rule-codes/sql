extension SQL.Search {
    public struct Query: Sendable, Hashable {
        public let text: String

        public let groups: [Group]

        public let literals: [String]

        public let exclusion: Group?

        public init?(_ text: some StringProtocol) {
            let collapsed = text.prefix(4 * Self.longest).split(whereSeparator: \.isWhitespace).joined(separator: " ")
            var kept = String(collapsed.prefix(Self.longest))
            while kept.last == " " { kept.removeLast() }
            var groups: [Group] = []
            var literals: [String] = []
            var excluded: [String] = []
            var joins = false
            for token in Self.tokens(kept) {
                if token.hasPrefix("-") {
                    let word = Self.word(token.dropFirst())
                    if !word.isEmpty { excluded.append(word) }
                    joins = false
                } else if token.hasPrefix("\"") {
                    let literal = String(token.filter { $0 != "\"" })
                    if !literal.isEmpty && !literals.contains(literal) { literals.append(literal) }
                    joins = false
                } else {
                    let word = Self.word(token)
                    if word.isEmpty { continue }
                    if word.lowercased() == "or" {
                        joins = !groups.isEmpty
                        continue
                    }
                    if joins, let last = groups.indices.last {
                        groups[last] = Group(words: groups[last].words + [word])
                    } else {
                        groups.append(Group(words: [word]))
                    }
                    joins = false
                }
            }
            guard !groups.isEmpty || !literals.isEmpty else { return nil }
            self.text = kept
            self.groups = groups
            self.literals = literals
            self.exclusion = excluded.isEmpty ? nil : Group(words: excluded)
        }
    }
}

extension SQL.Search.Query {
    public static let longest = 256

    public var capitalized: [String] {
        var words: [String] = []
        for word in groups.flatMap(\.words) where word.contains(where: \.isUppercase) && !words.contains(word) {
            words.append(word)
        }
        return words
    }

    public var any: Group? {
        let words = groups.flatMap(\.words)
        return words.isEmpty ? nil : Group(words: words)
    }

    static func tokens(_ text: String) -> [Substring] {
        var tokens: [Substring] = []
        var start: String.Index?
        var quoted = false
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            if character == "\"" { quoted.toggle() }
            if character.isWhitespace && !quoted {
                if let begun = start { tokens.append(text[begun..<index]) }
                start = nil
            } else if start == nil {
                start = index
            }
            index = text.index(after: index)
        }
        if let begun = start { tokens.append(text[begun...]) }
        return tokens
    }

    static func word(_ token: Substring) -> String {
        let letter: (Character) -> Bool = { $0.isLetter || $0.isNumber }
        guard let first = token.firstIndex(where: letter), let last = token.lastIndex(where: letter) else { return "" }
        return String(token[first...last])
    }
}
