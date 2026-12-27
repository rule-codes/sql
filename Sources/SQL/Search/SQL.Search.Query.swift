import Standard_Library_Extensions

extension SQL.Search {
    public struct Query: Sendable, Hashable {
        public let text: String

        public let groups: [Group]

        public let literals: [String]

        public let exclusion: Group?

        public init?(_ text: some StringProtocol) {
            let collapsed = text.prefix(4 * Self.longest).split(whereSeparator: \.isWhitespace).joined(separator: " ")
            var kept = String(collapsed.prefix(Self.longest))
            if kept.last == " " { _ = kept.popLast() }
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
                    if joins, var last = groups.popLast() {
                        last.add(word)
                        groups.append(last)
                    } else {
                        groups.append(Group(word))
                    }
                    joins = false
                }
            }
            guard !groups.isEmpty || !literals.isEmpty else { return nil }
            self.text = kept
            self.groups = groups
            self.literals = literals
            self.exclusion = Group(any: excluded)
        }
    }
}

extension SQL.Search.Query {
    public static var longest: Int { 256 }

    public var capitalized: [String] {
        var words: [String] = []
        for word in groups.flatMap(\.words) where word.contains(where: \.isUppercase) && !words.contains(word) {
            words.append(word)
        }
        return words
    }

    public var any: Group? {
        Group(any: groups.flatMap(\.words))
    }

    static func tokens(_ text: String) -> [Substring] {
        var quoted = false
        return text.split { character in
            quoted = quoted != (character == "\"")
            return character.isWhitespace && !quoted
        }
    }

    static func word(_ token: Substring) -> String {
        let outside: (Character) -> Bool = { !$0.isLetter && !$0.isNumber }
        return String(token.drop(while: outside).trimming(suffix: outside))
    }
}
