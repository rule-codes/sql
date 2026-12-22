import Cardinal
import SQL
import Testing

enum `SQL.Batch Tests` {}

extension `SQL.Batch Tests` {
    @Suite struct Test {
        @Test func `One statement takes at most 500 rows`() {
            #expect(SQL.Batch.maximum == 500)
        }
    }
}
