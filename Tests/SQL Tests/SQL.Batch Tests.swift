import Cardinal
import SQL
import Testing

enum `SQL.Batch Tests` {}

extension `SQL.Batch Tests` {
    @Suite struct Test {
        @Test func `Items come in order, in slices of at most the chunk size`() {
            var slices: [[Int]] = []
            SQL.Batch.forEach(Array(1...7), chunkSize: 3) { slices.append(Array($0)) }
            #expect(slices == [[1, 2, 3], [4, 5, 6], [7]])
        }

        @Test func `No items means no call`() {
            var calls = 0
            SQL.Batch.forEach([Int]()) { _ in calls += 1 }
            #expect(calls == 0)
        }

        @Test func `The default chunk size is 500`() {
            var counts: [Int] = []
            SQL.Batch.forEach(Array(0..<1_001)) { counts.append($0.count) }
            #expect(counts == [500, 500, 1])
        }

        @Test func `A chunk size below one is one`() {
            var counts: [Int] = []
            SQL.Batch.forEach([1, 2], chunkSize: 0) { counts.append($0.count) }
            #expect(counts == [1, 1])
        }

        @Test func `An error from the body stops the batch`() {
            var seen = 0
            #expect(throws: Stop.self) {
                try SQL.Batch.forEach(Array(1...9), chunkSize: 2) { (_: ArraySlice<Int>) throws(Stop) in
                    seen += 1
                    if seen == 2 { throw Stop() }
                }
            }
            #expect(seen == 2)
        }
    }

    struct Stop: Swift.Error {}
}
