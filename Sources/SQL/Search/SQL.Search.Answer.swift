extension SQL.Search {
    public enum Answer: Sendable, Hashable {
        case every([Hit])
        case some([Hit])
        case nearest([Hit])
    }
}

extension SQL.Search.Answer {
    public var hits: [SQL.Search.Hit] {
        switch self {
        case .every(let hits), .some(let hits), .nearest(let hits): hits
        }
    }
}
