#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import SQL
    import SQL_Test
    import Snapshot
    import Testing

    extension Allocations {
        @Test
        func `SQL Test strategies hold their two closures`() {
            Self.record("Snapshot.Strategy.sql where Input: SQL::SQL.Statement, Output == Swift.String", expected: 2) {
                Benchmark.consume(Snapshot.Strategy<SQL.Expression<Int>, Swift.String>.sql)
            }
            Self.record("Snapshot.Strategy.sql where Input: SQL.Query.Expression, Output == Swift.String", expected: 2) {
                Benchmark.consume(Snapshot.Strategy<SQL.Query.Aggregate<Int>, Swift.String>.sql)
            }
            Self.record("Snapshot.Strategy.rows(_:drawing:)", expected: 2) {
                Benchmark.consume(Snapshot.Strategy<Int, Swift.String>.rows { _ in [1] })
            }
        }
    }
#endif
