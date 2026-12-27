import Cardinal
import SQL
import Synchronization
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

    @Test func `the lines tell the total, the wait for a connection first, and then the costliest statements, and start again from nothing`() throws {
        let tally = SQL.Tally()
        tally.add(waiting: .seconds(1))
        tally.add(SQL.Observation(statement: "select 1\nfrom a", rows: 2, duration: .seconds(3)))
        tally.add(SQL.Observation(statement: "select 1\nfrom a", rows: 1, duration: .seconds(2), failure: "gone"))
        for number in 1...20 {
            tally.add(SQL.Observation(statement: "select \(number) from b", rows: 1, duration: .milliseconds(number)))
        }
        let lines = tally.lines()
        try #require(lines.count == 2 + Int(clamping: SQL.Tally.most))
        #expect(lines[0].contains("of 21 texts"))
        #expect(lines[1].hasSuffix(SQL.Tally.waiting))
        #expect(lines[2].hasSuffix("over 2 times, at most 3.0 seconds, 3 rows, 1 failed: select 1 from a"))
        #expect(lines[3].hasSuffix("select 20 from b"))
        #expect(tally.lines().isEmpty)
    }

    @Test func `a long statement is cut`() throws {
        let tally = SQL.Tally()
        tally.add(SQL.Observation(statement: String(repeating: "a", count: 10_000), rows: 0, duration: .seconds(1)))
        let line = try #require(tally.lines().last)
        #expect(line.count < Int(clamping: SQL.Tally.shown) + 200)
    }

    @Test func `a statement is shown as far as asked`() throws {
        let tally = SQL.Tally()
        tally.add(SQL.Observation(statement: "select 1", rows: 0, duration: .seconds(1)))
        let line = try #require(tally.lines(shown: 6).last)
        #expect(line.hasSuffix("0 failed: select"))
    }

    @Test func `rows past the largest count stay at the largest count`() throws {
        let tally = SQL.Tally()
        for _ in 1...2 { tally.add(SQL.Observation(statement: "select 1", rows: .max, duration: .zero)) }
        let sum = try #require(tally.take(1).first)
        #expect(sum.rows == .max)
        #expect(sum.count == 2)
        #expect(sum.failures == 0)
    }

    @Test(arguments: [(Int128.max, Int128.max), (Int128.max - 1, Int128.max), (Int128.min, Int128.min)])
    func `time past the longest duration stays at the longest`(attoseconds: Int128, total: Int128) throws {
        let duration = Duration(attoseconds: attoseconds)
        let tally = SQL.Tally()
        for _ in 1...2 { tally.add(SQL.Observation(statement: "select 1", rows: 0, duration: duration)) }
        let sum = try #require(tally.take(1).first)
        #expect(sum.total == Duration(attoseconds: total))
    }

    @Test func `the time of all statements and of all waits stays at the longest duration too`() throws {
        let longest = Duration(attoseconds: .max)
        let tally = SQL.Tally()
        for _ in 1...2 { tally.add(waiting: longest) }
        for number in 1...2 { tally.add(SQL.Observation(statement: "select \(number)", rows: 0, duration: longest)) }
        let lines = tally.lines()
        #expect(lines[0] == "statements: \(longest) in all, of 2 texts")
        #expect(lines[1] == "statements: \(longest) over 2 times, at most \(longest): \(SQL.Tally.waiting)")
    }
}

extension `SQL.Tally Tests` {
    actor Ticks {
        var left: Int

        init(_ left: Int) { self.left = left }

        func take() throws {
            guard left > 0 else { throw CancellationError() }
            left -= 1
        }
    }

    struct Ticking: Clock {
        struct Instant: InstantProtocol {
            let offset: Duration

            func advanced(by duration: Duration) -> Self { Self(offset: offset + duration) }
            func duration(to other: Self) -> Duration { other.offset - offset }
            static func < (lhs: Self, rhs: Self) -> Bool { lhs.offset < rhs.offset }
        }

        let ticks: Ticks
        var now: Instant { Instant(offset: .seconds(1)) }
        var minimumResolution: Duration { .zero }

        func sleep(until deadline: Instant, tolerance: Duration?) async throws { try await ticks.take() }
    }

    @Test func `a report says the lines after each interval, until its clock is cancelled`() async {
        let tally = SQL.Tally()
        tally.add(SQL.Observation(statement: "select 1", rows: 1, duration: .seconds(1)))
        // SAFETY: a report says its lines synchronously, so no actor can own what is said.
        let said = Mutex<[String]>([])
        await tally.report(every: .seconds(60), clock: Ticking(ticks: Ticks(2))) { line in said.withLock { $0.append(line) } }
        #expect(said.withLock { $0.count } == 2)
        #expect(said.withLock { $0.last }?.hasSuffix("select 1") == true)
    }
    @Test(arguments: [(Duration.seconds(86_400), 1), (.seconds(86_401), 2), (.seconds(200_000), 3), (.zero, 1), (Duration(attoseconds: .min), 1)])
    func `an interval is waited for in steps of at most a day`(interval: Duration, steps: Int) async {
        let tally = SQL.Tally()
        tally.add(SQL.Observation(statement: "select 1", rows: 1, duration: .seconds(1)))
        // SAFETY: a report says its lines synchronously, so no actor can own what is said.
        let said = Mutex<[String]>([])
        await tally.report(every: interval, clock: Ticking(ticks: Ticks(steps - 1))) { line in said.withLock { $0.append(line) } }
        #expect(said.withLock { $0.isEmpty })
        await tally.report(every: interval, clock: Ticking(ticks: Ticks(steps))) { line in said.withLock { $0.append(line) } }
        #expect(said.withLock { $0.count } == 2)
    }

    @Test func `an interval past the end of the clock waits until it is cancelled`() async {
        let tally = SQL.Tally()
        tally.add(SQL.Observation(statement: "select 1", rows: 1, duration: .seconds(1)))
        await tally.report(every: Duration(attoseconds: .max), clock: Ticking(ticks: Ticks(3))) { _ in Issue.record("the interval has not passed") }
        #expect(tally.take(1).count == 1)
    }
    @Test func `a report in a cancelled task says nothing`() async {
        let tally = SQL.Tally()
        tally.add(SQL.Observation(statement: "select 1", rows: 1, duration: .seconds(1)))
        await withTaskGroup(of: Void.self) { group in
            group.cancelAll()
            group.addTask {
                await tally.report(every: .zero, clock: Ticking(ticks: Ticks(5))) { _ in Issue.record("a cancelled report says a line") }
            }
        }
        #expect(tally.take(1).count == 1)
    }
}
