extension SQL.Tally {
    struct Sums {
        var statements: [String: Sum] = [:]
        var waits = Waits()
    }
}
