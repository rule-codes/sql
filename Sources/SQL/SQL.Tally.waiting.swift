public import Cardinal

extension SQL.Tally {
    public static let waiting = "waiting for a connection"

    public static let most: Cardinal = 8

    public static let shown = 400

    public func add(waiting duration: Duration) {
        add(SQL.Observation(statement: Self.waiting, rows: 0, duration: duration))
    }

    public func lines(most: Cardinal = SQL.Tally.most, shown: Int = SQL.Tally.shown) -> [String] {
        let sums = take(1_000)
        guard !sums.isEmpty else { return [] }
        let waits = sums.filter { $0.statement == Self.waiting }
        let statements = sums.filter { $0.statement != Self.waiting }
        let whole = statements.reduce(Duration.zero) { $0 + $1.total }
        return ["statements: \(whole) in all, of \(statements.count) texts"]
            + (waits + statements.prefix(Int(clamping: most))).map { sum in
                "statements: \(sum.total) over \(sum.count) times, at most \(sum.longest), \(sum.rows) rows, \(sum.failures) failed: "
                    + sum.statement.prefix(shown).split(whereSeparator: \.isNewline).joined(separator: " ")
            }
    }

    public func report(every interval: Duration, clock: some Clock<Duration>, say: @Sendable (String) -> Void) async {
        while !Task.isCancelled {
            do { try await clock.sleep(for: interval) } catch { return }
            for line in lines() { say(line) }
        }
    }
}
