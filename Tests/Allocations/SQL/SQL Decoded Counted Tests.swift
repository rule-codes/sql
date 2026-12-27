#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import ISO_9075_2
    import ISO_9075_3
    import SQL
    import SQL_Test_Support
    import Testing

    private struct Silent: ISO.`9075`.`3`.Connection {
        struct Plain: ISO.`9075`.`2`.Dialect {
            func placeholder(_ position: Ordinal) -> String { "?" }
        }

        let dialect = Plain()

        func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal { 0 }

        func fetchAll<Value>(
            _ statement: ISO.`9075`.`2`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> [Value] { [] }
    }

    extension Allocations {
        @Test
        func `The values of one loaded row take four allocations`() {
            let rows = [Laws.Row(id: 1, name: "a")]
            let query = Laws.Row.all.select()
            let connection = Silent()
            let loading = SQL.Loaded({ (name: String) in name }, SQL.Own(\Laws.Row.name))
            Self.record("SQL.Loaded.values(of:from:_:)", expected: 4) {
                do throws(ISO.`9075`.`3`.Error) { Benchmark.consume(try loading.values(of: rows, from: query, connection)) } catch { preconditionFailure("\(error)") }
            }
        }

        @Test
        func `An integer of any width is read from its row without an allocation`() throws {
            let row = SQL.Row(["value": .int(1)])
            let start = SQL.Query.Decoding.Row(row: row)
            Self.record("Int.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try Int(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
            Self.record("Int8.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try Int8(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
            Self.record("Int16.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try Int16(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
            Self.record("Int32.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try Int32(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
            Self.record("UInt.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try UInt(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
            Self.record("UInt8.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try UInt8(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
            Self.record("UInt16.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try UInt16(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
            Self.record("UInt32.init(decoder:)", expected: 0) {
                var decoder = start
                do throws(SQL.Query.Decoding.Error) { Benchmark.consume(try UInt32(decoder: &decoder)) } catch { preconditionFailure("\(error)") }
            }
        }

        @Test
        func `A window call and a match hold the segments of their text`() {
            let number = SQL.Expression<Int>("1")
            let text = SQL.Expression<String>("'a'")
            let second: Cardinal = 2
            Self.record("SQL.Query.Expression.nthValue(_:)", expected: 3) {
                Benchmark.consume(number.nthValue(second))
            }
            Self.record("SQL.Query.Expression.contains(literal:)", expected: 0) {
                Benchmark.consume(text.contains(literal: "a"))
            }
            Self.record("SQL.Query.Expression.hasPrefix(_:)", expected: 0) {
                Benchmark.consume(text.hasPrefix("a"))
            }
        }
    }
#endif
