extension SQL.Window {
    public enum Unit: Sendable, Hashable, CaseIterable {
        case rows
        case range
        case groups
    }
}

extension SQL.Window.Unit {
    var keyword: String {
        switch self {
        case .rows: "ROWS"
        case .range: "RANGE"
        case .groups: "GROUPS"
        }
    }
}
