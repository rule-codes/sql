#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Cardinal
    import ISO_9075
    import SQL
    import Testing

    extension Allocations {
        @Test
        func `SQL fragments build their segments and text`() {
            let newline = ISO.`9075`.Fragment.newline
            let none: _Null<SQL.Expression<Int>> = nil
            let condition = SQL.Expression<Bool>(newline)
            let number = SQL.Expression<Int>(newline)
            let optional: SQL.Expression<Int>? = number
            let collation = SQL.Collations.Named("a")
            let aggregate = SQL.Query.Aggregate<Int>(newline)
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            let fragments: [ISO.`9075`.Fragment] = [newline]
            let blocks: [[ISO.`9075`.Fragment]] = [fragments]
            Self.record("ISO.`9075`.Fragment.newline", expected: 1) {
                Benchmark.consume(ISO.`9075`.Fragment.newline)
            }
            Self.record("ISO.`9075`.Fragment.indented()", expected: 1) {
                Benchmark.consume(newline.indented())
            }
            Self.record("_Null.queryFragment", expected: 3) {
                Benchmark.consume(none.queryFragment)
            }
            Self.record("SQL.Expression<Bool>.toggle()", expected: 4) {
                var toggled = condition
                toggled.toggle()
                Benchmark.consume(toggled)
            }
            Self.record("SQL.Expression.negate()", expected: 4) {
                var negated = number
                negated.negate()
                Benchmark.consume(negated)
            }
            Self.record("SQL.Collation.queryFragment", expected: 2) {
                Benchmark.consume(collation.queryFragment)
            }
            Self.record("SQL.Query.Expression.count(filter:)", expected: 3) {
                Benchmark.consume(SQL.Query.Aggregate<Int>.count())
            }
            Self.record("SQL.Query.Aggregate.queryFragment", expected: 4) {
                Benchmark.consume(aggregate.queryFragment)
            }
            Self.record("SQL.Query.Bindable.queryFragment", expected: 1) {
                Benchmark.consume(bytes.queryFragment)
            }
            Self.record("SQL.Query.Builder<Bool>.buildArray(_:)", expected: 2) {
                Benchmark.consume(SQL.Query.Builder<Bool>.buildArray(blocks))
            }
            Self.record("SQL.Query.Builder<_StatementClause>.buildBlock(_:_:)", expected: 2) {
                Benchmark.consume(SQL.Query.Builder<_StatementClause>.buildBlock(fragments, fragments))
            }
            Self.record("Optional.queryFragment", expected: 2) {
                Benchmark.consume(optional.queryFragment)
            }
        }

        @Test
        func `SQL Window ntile builds its call`() {
            let buckets: Cardinal = 1
            Self.record("SQL.Window.ntile(_:)", expected: 6) {
                Benchmark.consume(SQL.Window.ntile(buckets))
            }
        }
    }
#endif
