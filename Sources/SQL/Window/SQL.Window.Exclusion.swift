extension SQL.Window {
    public enum Exclusion: Sendable, Hashable, CaseIterable {
        case currentRow
        case group
        case ties
        case noOthers
    }
}

extension SQL.Window.Exclusion {
    var clause: String {
        switch self {
        case .currentRow: "EXCLUDE CURRENT ROW"
        case .group: "EXCLUDE GROUP"
        case .ties: "EXCLUDE TIES"
        case .noOthers: "EXCLUDE NO OTHERS"
        }
    }
}
