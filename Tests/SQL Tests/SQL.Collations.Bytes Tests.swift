import SQL
import Testing

@Suite struct `SQL.Collations.Bytes Tests` {
    @Test func `the order by bytes has the name the standard gives it`() {
        #expect(SQL.Collations.Bytes().name == "UCS_BASIC")
    }
}
