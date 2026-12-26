extension SQL.Search {
    public enum Field: Int, Sendable, Hashable, CaseIterable {
        case title
        case secondary
        case text
    }
}
