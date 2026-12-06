import SQL
import SQL_Macros
import Testing
import Time

@Table
private struct Stamp {
    let id: Int
    var date = Time.Instant(secondsSinceUnixEpoch: 42)
}

enum `Inferred Column Tests` {}

extension `Inferred Column Tests` {
    @Suite struct `A column typed by its initializer` {
        @Test func `counts in the width of its table and of its draft`() {
            #expect(Stamp._columnWidth == 2)
            #expect(Stamp.Draft._columnWidth == 2)
        }
    }
}
