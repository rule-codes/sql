extension SQL {
    public enum Quantifier: Sendable, Hashable, CaseIterable {
        case all

        case distinct
    }
}
