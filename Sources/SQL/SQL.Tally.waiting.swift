public import Cardinal

extension SQL.Tally {
    public static let waiting = "waiting for a connection"

    public static let most: Cardinal = 8

    public static let shown: Cardinal = 400

    public func lines(most: Cardinal = SQL.Tally.most, shown: Cardinal = SQL.Tally.shown) -> [String] {
        let (statements, waits) = drain()
        guard !statements.isEmpty || waits.count > 0 else { return [] }
        let whole = statements.reduce(Duration.zero) { $0.saturating(adding: $1.total) }
        var lines = ["statements: \(whole) in all, of \(statements.count) texts"]
        if waits.count > 0 {
            lines.append("statements: \(waits.total) over \(waits.count) times, at most \(waits.longest): \(Self.waiting)")
        }
        return lines
            + statements.prefix(most).map { sum in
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
