import ISO_9075

extension SQL.CTE {
    public enum Materialization: Hashable, Sendable {
        case materialized
        case notMaterialized
    }
}

extension SQL.CTE.Materialization {
    var queryFragment: ISO.`9075`.Fragment {
        switch self {
        case .materialized: "MATERIALIZED "
        case .notMaterialized: "NOT MATERIALIZED "
        }
    }
}
