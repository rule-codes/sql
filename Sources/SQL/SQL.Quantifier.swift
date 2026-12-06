extension SQL {
    /// The set quantifier of ISO 9075: whether duplicate rows or values are kept or removed.
    public enum Quantifier: Sendable, Hashable, CaseIterable {
        case all

        case distinct
    }
}
