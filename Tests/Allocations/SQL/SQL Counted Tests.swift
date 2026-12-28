#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Cardinal
    import ISO_9075_2
    import SQL
    import Tagged
    import Time
    import Testing

    extension Allocations {
        @Test
        func `SQL fragments build their segments and text`() {
            let newline = ISO.`9075`.`2`.Fragment.newline
            let none: _Null<SQL.Expression<Int>> = nil
            let condition = SQL.Expression<Bool>(newline)
            let number = SQL.Expression<Int>(newline)
            let optional: SQL.Expression<Int>? = number
            let collation = SQL.Collations.Named("a")
            let aggregate = SQL.Query.Aggregate<Int>(newline)
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            let fragments: [ISO.`9075`.`2`.Fragment] = [newline]
            let blocks: [[ISO.`9075`.`2`.Fragment]] = [fragments]
            Self.record("ISO.`9075`.`2`.Fragment.newline", expected: 1) {
                Benchmark.consume(ISO.`9075`.`2`.Fragment.newline)
            }
            Self.record("ISO.`9075`.`2`.Fragment.indented()", expected: 1) {
                Benchmark.consume(newline.indented())
            }
            Self.record("_Null.fragment", expected: 2) {
                Benchmark.consume(none.fragment)
            }
            Self.record("SQL.Expression<Bool>.toggle()", expected: 2) {
                var toggled = condition
                toggled.toggle()
                Benchmark.consume(toggled)
            }
            Self.record("SQL.Expression.negate()", expected: 2) {
                var negated = number
                negated.negate()
                Benchmark.consume(negated)
            }
            Self.record("SQL.Collation.fragment", expected: 2) {
                Benchmark.consume(collation.fragment)
            }
            Self.record("SQL.Collations.Bytes.fragment", expected: 1) {
                Benchmark.consume(SQL.Collations.Bytes().fragment)
            }
            Self.record("SQL.Query.Expression.count(filter:)", expected: 3) {
                Benchmark.consume(SQL.Query.Aggregate<Int>.count())
            }
            Self.record("SQL.Query.Aggregate.fragment", expected: 1) {
                Benchmark.consume(aggregate.fragment)
            }
            Self.record("SQL.Query.Bindable.fragment", expected: 1) {
                Benchmark.consume(bytes.fragment)
            }
            Self.record("SQL.Query.Builder<Bool>.buildArray(_:)", expected: 2) {
                Benchmark.consume(SQL.Query.Builder<Bool>.buildArray(blocks))
            }
            Self.record("SQL.Query.Builder<_StatementClause>.buildBlock(_:_:)", expected: 2) {
                Benchmark.consume(SQL.Query.Builder<_StatementClause>.buildBlock(fragments, fragments))
            }
            Self.record("Optional.fragment", expected: 1) {
                Benchmark.consume(optional.fragment)
            }
        }

        @Test
        func `SQL Window ntile builds its call`() {
            let buckets: Cardinal = 1
            Self.record("SQL.Window.ntile(_:)", expected: 2) {
                Benchmark.consume(SQL.Window.ntile(buckets))
            }
        }

        @Test
        func `SQL Window functions hold the segments of their call`() {
            let aggregate = SQL.Query.Aggregate<Int>(ISO.`9075`.`2`.Fragment.newline)
            Self.record("SQL.Window.rowNumber()", expected: 1) {
                Benchmark.consume(SQL.Window.rowNumber())
            }
            Self.record("SQL.Window.rank()", expected: 1) {
                Benchmark.consume(SQL.Window.rank())
            }
            Self.record("SQL.Window.denseRank()", expected: 1) {
                Benchmark.consume(SQL.Window.denseRank())
            }
            Self.record("SQL.Window.percentRank()", expected: 1) {
                Benchmark.consume(SQL.Window.percentRank())
            }
            Self.record("SQL.Window.cumeDist()", expected: 1) {
                Benchmark.consume(SQL.Window.cumeDist())
            }
            Self.record("SQL.Query.Aggregate.over()", expected: 1) {
                Benchmark.consume(aggregate.over())
            }
            Self.record("SQL.Query.Aggregate.over(_:)", expected: 1) {
                Benchmark.consume(aggregate.over { $0 })
            }
        }

        @Test
        func `SQL Primary and Search Snippet hold what they are made of`() {
            let run = SQL.Search.Snippet.Run(text: "a", highlighted: true)
            let snippets = [SQL.Search.Snippet(runs: [run])]
            Self.record("SQL.Primary.init(name:schema:correlation:fragment:)", expected: 1) {
                Benchmark.consume(SQL.Primary(name: "a"))
            }
            Self.record("SQL.Search.Snippet.init(merging:)", expected: 1) {
                Benchmark.consume(SQL.Search.Snippet(merging: snippets))
            }
        }

        @Test
        func `SQL parameters allocate only the text they hold`() {
            let instant = Time.Instant.Text(output: Time.Instant(secondsSinceUnixEpoch: 1))
            let optional: Int? = 1
            let tagged = Tagged<Bool, Int>(1)
            var interpolation = ISO.`9075`.`2`.Fragment.StringInterpolation(literalCapacity: 1, interpolationCount: 1)
            Self.record("Time.Instant.Text.parameter", expected: 1) {
                Benchmark.consume(instant.parameter)
            }
            Self.record("Optional.parameter", expected: 0) {
                Benchmark.consume(optional.parameter)
            }
            Self.record("Tagged.parameter", expected: 0) {
                Benchmark.consume(tagged.parameter)
            }
            Self.record("Tagged.fragment", expected: 1) {
                Benchmark.consume(tagged.fragment)
            }
            Self.record("ISO.`9075`.`2`.Fragment.StringInterpolation.appendInterpolation(bind: QueryValue?)", expected: 0) {
                Benchmark.consume(interpolation.appendInterpolation(bind: optional))
            }
        }
    }
#endif
