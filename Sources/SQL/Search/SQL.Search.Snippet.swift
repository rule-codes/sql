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

    public var highlighted: [String] { runs.filter(\.highlighted).map(\.text) }
}

extension SQL.Search.Snippet {
    public init(merging snippets: [Self]) {
        guard let first = snippets.first else {
            self.init(runs: [])
            return
        }
        let text = Array(first.text)
        var marked = Array(repeating: false, count: text.count)
        for snippet in snippets where snippet.text == first.text {
            var offset = 0
            for run in snippet.runs {
                if run.highlighted {
                    for index in offset..<(offset + run.text.count) { marked[index] = true }
                }
                offset += run.text.count
            }
        }
        var runs: [Run] = []
        for (character, highlighted) in zip(text, marked) {
            if let last = runs.last, last.highlighted == highlighted {
                runs.removeLast()
                runs.append(Run(text: last.text + String(character), highlighted: highlighted))
            } else {
                runs.append(Run(text: String(character), highlighted: highlighted))
            }
        }
        self.init(runs: runs)
    }
}

extension SQL.Search.Snippet {
    public var marked: String {
        runs.map { $0.highlighted ? "\(Self.open)\($0.text)\(Self.close)" : $0.text }.joined()
    }
}
