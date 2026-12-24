import ISO_9075_2

extension SQL.CTE {
    public enum Materialization: Hashable, Sendable {
        case materialized
        case notMaterialized
    }
}

extension SQL.CTE.Materialization {
    var fragment: ISO.`9075`.`2`.Fragment {
        switch self {
        case .materialized: "MATERIALIZED "
        case .notMaterialized: "NOT MATERIALIZED "
        }
    }
}
