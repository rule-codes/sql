extension SQL.Search {
    enum Analysis {}
}

extension SQL.Search.Analysis {
    static let parts = 8

    static func folded(_ text: some StringProtocol) -> String {
        SQL.Search.Words.normalized(text).joined(separator: " ")
    }

    static func terms(_ text: some StringProtocol) -> Set<String> {
        var terms: Set<String> = []
        for word in SQL.Search.Words.normalized(text) {
            terms.insert(word)
            let runs = word.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            if runs.count > Self.parts {
                for run in runs { terms.insert(String(run)) }
                continue
            }
            for first in runs.indices {
                for last in first..<runs.endIndex {
                    terms.insert(String(word[runs[first].startIndex..<runs[last].endIndex]))
                }
            }
        }
        return terms
    }

    static func grams(_ term: some StringProtocol) -> Set<String> {
        let padded = Array("  \(term) ")
        var grams: Set<String> = []
        for start in padded.indices.dropLast(2) {
            grams.insert(String(padded[start..<start + 3]))
        }
        return grams
    }
}
