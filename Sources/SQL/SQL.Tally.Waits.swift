internal import Cardinal

extension SQL.Tally {
    struct Waits {
        var count: Cardinal = 0
        var total: Duration = .zero
        var longest: Duration = .zero
    }
}

extension SQL.Tally.Waits {
    mutating func add(_ duration: Duration) {
        count = count.add.saturating(1)
        total = total.saturating(adding: duration)
        longest = max(longest, duration)
    }
}
