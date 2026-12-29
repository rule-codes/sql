import SQL
import Testing

@Suite struct `SQL.Search.Key Tests` {
    @Test func `a key comes back from its text and from its number`() {
        let key: SQL.Search.Key = -7
        #expect(SQL.Search.Key(key.description) == key)
        #expect(SQL.Search.Key(rawValue: Int(key)) == key)
    }

    @Test(arguments: ["", "seven", "7.0", "9223372036854775808"])
    func `a text that is no number is no key`(text: String) {
        #expect(SQL.Search.Key(text) == nil)
    }
}
