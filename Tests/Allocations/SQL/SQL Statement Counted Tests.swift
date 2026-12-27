#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Decimal
    import ISO_9075_2
    import ISO_9075_3
    import JSON
    import SQL
    import SQL_Test_Support
    import Testing

    extension Allocations {
        @Test
        func `A row is written through the array and the closure of each of its two columns`() {
            let row = Laws.Row(id: 1, name: "a")
            let listed = [row]
            let columns: UInt = 2
            let array: UInt = 1
            let closure: UInt = 1
            let frame: UInt = 1
            let fragment: UInt = 1
            let definition = columns * (array + closure) + 2 * array
            let optionals = array + columns * (frame + closure)
            let names = array + columns * frame
            let cells = array + columns * (frame + fragment)
            let layout = array + array + columns * frame
            let rows = definition + array + frame + cells + layout
            let joined = definition + columns * fragment + array
            let query = definition + columns * fragment + 4 * array
            Self.record("Optional.Definition.all", expected: definition + optionals) {
                Benchmark.consume(Laws.Row?.Definition.all)
            }
            Self.record("Optional.Definition.writable", expected: definition + optionals) {
                Benchmark.consume(Laws.Row?.Definition.writable)
            }
            Self.record("SQL.Table.fragment", expected: joined) {
                Benchmark.consume(row.fragment)
            }
            Self.record("SQL.Table.query", expected: query) {
                Benchmark.consume(row.query)
            }
            Self.record("SQL.Query.Partial.exists()", expected: query + joined + 2 * array) {
                Benchmark.consume(row.exists())
            }
            let opening = ISO.`9075`.`2`.Fragment.StringInterpolation(literalCapacity: 1, interpolationCount: 1)
            Self.record("ISO.`9075`.`2`.Fragment.StringInterpolation.appendInterpolation(_: some SQL.Query.Partial)", expected: query + 2 * array) {
                var interpolation = opening
                interpolation.appendInterpolation(row)
                Benchmark.consume(interpolation)
            }
            Self.record("SQL.Rows.Builder.buildExpression(_: [Value])", expected: rows) {
                Benchmark.consume(SQL.Rows<Laws.Row>.Builder.buildExpression(listed))
            }
            Self.record("SQL.Rows.Builder.buildExpression(_: Value)", expected: array + rows) {
                Benchmark.consume(SQL.Rows<Laws.Row>.Builder.buildExpression(row))
            }
            Self.record("SQL.Table.insertion(_:)", expected: closure + definition + names + array + rows) {
                Benchmark.consume(Laws.Row.insertion(row))
            }
            Self.record("SQL.Seeds.Builder.buildExpression(_: T) where T: SQL.Table", expected: array + definition + cells + closure) {
                Benchmark.consume(SQL.Seeds.Builder.buildExpression(row))
            }
            Self.record("SQL.Seeds.Builder.buildExpression(_: [T]) where T: SQL.Table", expected: array + frame + definition + cells + closure) {
                Benchmark.consume(SQL.Seeds.Builder.buildExpression(listed))
            }
        }

        @Test
        func `A table is named by its quoted name, which its primary holds`() {
            let row = Laws.Row.self
            let name: UInt = 1
            let opening = ISO.`9075`.`2`.Fragment.StringInterpolation(literalCapacity: 1, interpolationCount: 1)
            Self.record("ISO.`9075`.`2`.Fragment.StringInterpolation.appendInterpolation(_: T.Type)", expected: name + 1) {
                var interpolation = opening
                interpolation.appendInterpolation(row)
                Benchmark.consume(interpolation)
            }
            Self.record("Optional.primary", expected: name + name) {
                Benchmark.consume(Laws.Row?.primary)
            }
        }

        @Test
        func `A select keeps its clauses in one box and writes them into one growing list`() {
            let grouping = Never.columns
            let bound: SQL.Expression<Int>? = SQL.Expression("1")
            let box: UInt = 1
            let array: UInt = 1
            let name: UInt = 1
            let closure: UInt = 1
            let aggregate = name + 2 * array + array
            let reference = array + name + array
            let columns = 2 * reference + 2 * array
            let query = 3 * array
            Self.record("SQL.Table.distinct()", expected: box) {
                Benchmark.consume(Laws.Row.distinct())
            }
            Self.record("SQL.Table.limit(_: (some SQL.Query.Expression<Int>)?)", expected: box) {
                Benchmark.consume(Laws.Row.limit(bound))
            }
            Self.record("SQL.Table.offset(_: (some SQL.Query.Expression<Int>)?)", expected: box) {
                Benchmark.consume(Laws.Row.offset(bound))
            }
            Self.record("SQL.Table.group(by: (Definition) -> C)", expected: box + 2 * array) {
                Benchmark.consume(Laws.Row.group(by: { _ in grouping }) as SQL.SelectOf<Laws.Row>)
            }
            Self.record("SQL.Table.count()", expected: 2 * box + aggregate + 2 * array) {
                Benchmark.consume(Laws.Row.count())
            }
            Self.record("SQL.Table.exists()", expected: box + name + closure + columns + array + query + 2 * array) {
                Benchmark.consume(Laws.Row.exists())
            }
        }

        @Test
        func `An operator that assigns writes its sign and its right side into new segments and text`() {
            let sign: UInt = 1
            let side: UInt = 1
            let segments: UInt = 2
            let number = SQL.Expression<Int>("a")
            Self.record("SQL.Expression.+=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed += 1
                Benchmark.consume(changed)
            }
            Self.record("SQL.Expression.-=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed -= 1
                Benchmark.consume(changed)
            }
            Self.record("SQL.Expression.*=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed *= 1
                Benchmark.consume(changed)
            }
            Self.record("SQL.Expression./=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed /= 1
                Benchmark.consume(changed)
            }
            Self.record("SQL.Expression.&=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed &= 1
                Benchmark.consume(changed)
            }
            Self.record("SQL.Expression.|=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed |= 1
                Benchmark.consume(changed)
            }
            Self.record("SQL.Expression.<<=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed <<= 1
                Benchmark.consume(changed)
            }
            Self.record("SQL.Expression.>>=(_:_:)", expected: sign + side + segments) {
                var changed = number
                changed >>= 1
                Benchmark.consume(changed)
            }
        }

        @Test
        func `A call and a window are written into new segments and text`() {
            let expression = Never.columns
            let call = SQL.Query.Function<Int>("f")
            let ranked: SQL.Window.Function<Int> = SQL.Window.rowNumber()
            let segments: UInt = 2
            let text: UInt = 1
            let list: UInt = 1
            Self.record("SQL.Query.Function.fragment", expected: segments) {
                Benchmark.consume(call.fragment)
            }
            Self.record("SQL.Window.Function.fragment", expected: segments + text) {
                Benchmark.consume(ranked.fragment)
            }
            Self.record("SQL.Window.Specification.partition(by: some SQL.Query.Expression)", expected: list) {
                Benchmark.consume(SQL.Window.Specification().partition(by: expression))
            }
            Self.record("SQL.Window.Specification.order(by: some SQL.Query.Expression)", expected: list + list) {
                Benchmark.consume(SQL.Window.Specification().order(by: expression))
            }
        }

        @Test
        func `A section lists the orderings of its expression`() {
            let key = SQL.Expression<Int>("a")
            Self.record("SQL.Sectioning.init(_: some SQL.Query.Expression<Key>)", expected: 1) {
                Benchmark.consume(SQL.Sectioning<Int>(key))
            }
            Self.record("SQL.Sectioning.Builder.buildExpression(_: some SQL.Query.Expression<Key>)", expected: 1) {
                Benchmark.consume(SQL.Sectioning<Int>.Builder.buildExpression(key))
            }
        }

        @Test
        func `A search keeps the list of its words, of its tokens, of its groups and of each group`() {
            Self.record("SQL.Search.Query.init(_:)", expected: 4) {
                Benchmark.consume(SQL.Search.Query("a"))
            }
        }

        @Test
        func `A group of a search keeps the list of its words`() {
            Self.record("SQL.Search.Query.Group.init(_:_:)", expected: 1) {
                Benchmark.consume(SQL.Search.Query.Group("a"))
            }
        }

        @Test
        func `Filters, whole tables and mapped columns allocate the lists they hold`() {
            let one = Laws.Row.where { $0.name.eq("a") }
            let other = Laws.Row.where { $0.name.eq("b") }
            let pair = Laws.Row.select { ($0.id, $0.name) }
            let part = SQL.Rows<Int>.Builder.buildExpression(1)
            let parts = [part, part]
            Self.record("SQL.Where.and(_:)", expected: 7) {
                Benchmark.consume(one.and(other))
            }
            Self.record("SQL.Where.or(_:)", expected: 7) {
                Benchmark.consume(one.or(other))
            }
            Self.record("SQL.Select.map(_:)", expected: 3) {
                Benchmark.consume(pair.map { ($1, $0) })
            }
            Self.record("SQL.Query.Select.star()", expected: 13) {
                Benchmark.consume(Laws.Row.all.star())
            }
            Self.record("SQL.Rows.Builder.buildArray(_:)", expected: 3) {
                Benchmark.consume(SQL.Rows<Int>.Builder.buildArray(parts))
            }
        }

        @Test
        func `A snippet keeps the list of its runs`() {
            Self.record("SQL.Search.Snippet.init(marked:)", expected: 1) {
                Benchmark.consume(SQL.Search.Snippet(marked: "a"))
            }
        }

        @Test
        func `A kept row holds the list of its columns and the list of its values`() {
            let pairs: KeyValuePairs<String, ISO.`9075`.`2`.Value> = ["a": .null]
            let row = SQL.Row(pairs)
            let list: UInt = 1
            Self.record("SQL.Row.init(_: KeyValuePairs<String, ISO.`9075`.`2`.Value>)", expected: list + list) {
                Benchmark.consume(SQL.Row(pairs))
            }
            Self.record("SQL.Row.init(_: some ISO.`9075`.`3`.Row & ~Escapable)", expected: list) {
                do throws(ISO.`9075`.`3`.Error) {
                    Benchmark.consume(try SQL.Row(row))
                } catch {}
            }
        }

        @Test
        func `A decimal is bound as its text, which is written as bytes first`() {
            let number = Decimal.Format128.nan
            Self.record("Decimal.Format128.parameter", expected: 1) {
                Benchmark.consume(number.parameter)
            }
        }

        @Test
        func `A page names the shape of its members and grows the buffer it is written to`() {
            let page = SQL.Page<Bool>(rows: [true], more: true)
            let coder = SQL.Page<Bool>.Coder()
            let list: UInt = 1
            let nested: UInt = 1
            let growth: UInt = 3
            Self.record("SQL.Page.Coder.shape", expected: list + nested + nested) {
                Benchmark.consume(coder.shape)
            }
            Self.record("SQL.Page.Coder.serialize(_:into:)", expected: growth) {
                var buffer: [UInt8] = []
                do throws(JSON.Error) {
                    Benchmark.consume(try coder.serialize(page, into: &buffer))
                } catch {}
                Benchmark.consume(buffer)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A transaction needs one more slab of memory for the frames of its task`() {
            let database = SQL.Recording()
            let awaited = SQL.Awaited<SQL.Recording> { database }
            let slab: UInt = 1
            Self.record("SQL.Awaited.alter(_:)", expected: slab) {
                do throws(ISO.`9075`.`3`.Failure<Never>) {
                    Benchmark.consume(try await awaited.alter { _ in 1 })
                } catch {}
            }
            Self.record("ISO.`9075`.`3`.Reader.read(as:_:)", expected: slab) {
                do throws(ISO.`9075`.`3`.Error) {
                    Benchmark.consume(try await database.read(as: ISO.`9075`.`3`.Error.self) { _ in 1 })
                } catch {}
            }
            Self.record("ISO.`9075`.`3`.Reader.reachable", expected: slab) {
                Benchmark.consume(await database.reachable)
            }
            Self.record("ISO.`9075`.`3`.Database.write(as:_:)", expected: slab) {
                do throws(ISO.`9075`.`3`.Error) {
                    Benchmark.consume(try await database.write(as: ISO.`9075`.`3`.Error.self) { _ in 1 })
                } catch {}
            }
        }
    }
#endif
