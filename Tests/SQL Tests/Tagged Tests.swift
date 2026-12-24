#if Tagged
    import ISO_9075_2
    import SQL
    import SQL_Test_Support
    import Tagged
    import Testing

    private enum Key {}

    @Suite struct `Tagged Tests` {
        @Test func `a tagged value is written, bound and read as what its tag wraps`() throws {
            typealias Number = Tagged<Key, Int>
            let number = Number(_unchecked: 7)
            #expect(number.parameter == .int(7))
            #expect(try Numbered().render(number.fragment).values == [.int(7)])
            #expect(number.output.underlying == 7)
            #expect(Number(output: number.output).underlying == 7)
            var row = SQL.Query.Decoding.Row(row: SQL.Row(["number": .int(8)]))
            #expect(try Number(decoder: &row).underlying == 8)
        }

        @Test func `a tagged column is read as the column of what its tag wraps`() throws {
            #expect(try Numbered().render(Tagged<Key, Packed>.fragment(decoding: "x")).sql == "unpack(x)")
            let truth = try Numbered().render(Bool._queryFragment(jsonEncoding: "x")).sql
            #expect(try Numbered().render(Tagged<Key, Bool>._queryFragment(jsonEncoding: "x")).sql == truth)
            #expect(try Numbered().render(Tagged<Key, Bool>._queryFragment(jsonDecoding: "x")).sql == "x")
        }
    }
#endif
