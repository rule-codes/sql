extension SQL.Search {
    public struct Index: Sendable, Hashable {
        public let name: String

        public init(_ name: String) {
            self.name = name
        }
    }
}

extension SQL.Search.Index {
    public var words: String { "\(name)_words" }

    public var grams: String { "\(name)_grams" }

    public var stems: String { "\(name)_stems" }
}
