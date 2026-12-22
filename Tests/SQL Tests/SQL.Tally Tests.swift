import Cardinal
import SQL
import Testing

@Suite struct `SQL.Tally Tests` {
    @Test func `a tally adds up each statement by its text, gives the costliest first, and starts again once taken`() throws {
        let tally = SQL.Tally()
        tally.add(SQL.Observation(statement: "select 2", rows: 1, duration: .seconds(1)))
        tally.add(SQL.Observation(statement: "select 1", rows: 2, duration: .seconds(3)))
        tally.add(SQL.Observation(statement: "select 1", rows: 1, duration: .seconds(2), failure: "gone"))
        tally.add(SQL.Observation(statement: "select 3", rows: 0, duration: .milliseconds(1)))
        let sums = tally.take(2)
        #expect(sums.map(\.statement) == ["select 1", "select 2"])
        let first = try #require(sums.first)
        #expect(first.count == 2)
        #expect(first.failures == 1)
        #expect(first.rows == 3)
        #expect(first.total == .seconds(5))
        #expect(first.longest == .seconds(3))
        #expect(tally.take(10).isEmpty)
    }
}
