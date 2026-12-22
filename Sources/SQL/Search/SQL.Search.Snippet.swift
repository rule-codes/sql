extension SQL.Search {
    public struct Snippet: Sendable, Hashable {
        public let runs: [Run]

        public init(marked: some StringProtocol) {
            var runs: [Run] = []
            var current = ""
            var highlighted = false
            for character in marked {
                let toggles = highlighted ? character == Self.close : character == Self.open
                if toggles {
                    if !current.isEmpty { runs.append(Run(text: current, highlighted: highlighted)) }
                    current = ""
                    highlighted.toggle()
                } else if character != Self.open && character != Self.close {
                    current.append(character)
                }
            }
            if !current.isEmpty { runs.append(Run(text: current, highlighted: highlighted)) }
            self.runs = runs.reduce(into: []) { merged, run in
                if let last = merged.last, last.highlighted == run.highlighted {
                    merged.removeLast()
                    merged.append(Run(text: last.text + run.text, highlighted: run.highlighted))
                } else {
                    merged.append(run)
                }
            }
        }

        public init(runs: [Run]) {
            self.runs = runs
        }
    }
}

extension SQL.Search.Snippet {
    public static let open: Character = "⟪"

    public static let close: Character = "⟫"

    public var text: String { runs.map(\.text).joined() }

    public var highlighted: [String] { runs.compactMap { $0.highlighted ? $0.text : nil } }
}

extension SQL.Search.Snippet {
    public init(merging snippets: [Self]) {
        guard let first = snippets.first else {
            self.init(runs: [])
            return
        }
        var runs: [Run] = []
        runs.reserveCapacity(first.runs.count)
        var offset = 0
        for run in first.runs {
            var rest = Substring(run.text).utf8
            while !rest.isEmpty {
                var highlighted = false
                var length = rest.count
                for snippet in snippets where snippet.bytes.elementsEqual(first.bytes) {
                    guard let found = snippet.run(at: offset) else { continue }
                    highlighted = highlighted || found.highlighted
                    length = min(length, found.rest)
                }
                let text = String(Substring(rest.prefix(length)))
                if let last = runs.last, last.highlighted == highlighted {
                    runs.removeLast()
                    runs.append(Run(text: last.text + text, highlighted: highlighted))
                } else {
                    runs.append(Run(text: text, highlighted: highlighted))
                }
                rest = rest.dropFirst(length)
                offset += length
            }
        }
        self.init(runs: runs)
    }

    private var bytes: some Swift.Sequence<UInt8> { runs.lazy.flatMap { $0.text.utf8 } }

    private func run(at offset: Int) -> (highlighted: Bool, rest: Int)? {
        var end = 0
        for run in runs {
            end += run.text.utf8.count
            if offset < end { return (run.highlighted, end - offset) }
        }
        return nil
    }
}

extension SQL.Search.Snippet {
    public var marked: String {
        runs.map { $0.highlighted ? "\(Self.open)\($0.text)\(Self.close)" : $0.text }.joined()
    }
}
