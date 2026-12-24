public import Cardinal
internal import ISO_9075_2

extension SQL {
    public enum Window {}
}

extension SQL.Window {
    public static func rowNumber() -> Function<Int> {
        Function<Int>("row_number")
    }

    public static func rank() -> Function<Int> {
        Function<Int>("rank")
    }

    public static func denseRank() -> Function<Int> {
        Function<Int>("dense_rank")
    }

    public static func percentRank() -> Function<Double> {
        Function<Double>("percent_rank")
    }

    public static func cumeDist() -> Function<Double> {
        Function<Double>("cume_dist")
    }

    public static func ntile(_ buckets: Cardinal) -> Function<Int> {
        precondition(buckets > 0, "ntile buckets must be positive")
        return Function("ntile", [ISO.`9075`.`2`.Fragment(buckets.description)])
    }
}
