public import Cardinal
internal import ISO_9075_2

extension SQL.Window {
    public enum Bound: Sendable, Hashable {
        case unboundedPreceding
        case preceding(Cardinal)
        case currentRow
        case following(Cardinal)
        case unboundedFollowing
    }
}

extension SQL.Window.Bound {
    var fragment: ISO.`9075`.`2`.Fragment {
        switch self {
        case .unboundedPreceding: "UNBOUNDED PRECEDING"
        case .preceding(let offset): "\(raw: offset.description) PRECEDING"
        case .currentRow: "CURRENT ROW"
        case .following(let offset): "\(raw: offset.description) FOLLOWING"
        case .unboundedFollowing: "UNBOUNDED FOLLOWING"
        }
    }
}
