import Foundation
import ISO_9075_2
import SQL
import SQL_Foundation_Integration
import SQL_Test_Support
import Testing

private func row(_ value: ISO.`9075`.`2`.Value) -> SQL.Query.Decoding.Row<SQL.Row> {
    SQL.Query.Decoding.Row(row: SQL.Row(["value": value]))
}

@Suite struct `URL+SQL.Query.Bindable Tests` {
    @Test func `a URL is stored as its text and reads back`() throws {
        let url = try #require(URL(string: "https://example.com/a?b=c"))
        #expect(url.parameter == .text("https://example.com/a?b=c"))
        var stored = row(url.parameter)
        #expect(try URL(decoder: &stored) == url)
    }

    @Test func `text that is no URL is refused`() {
        var stored = row(.text(""))
        #expect(throws: SQL.Query.Decoding.Error.self) { try URL(decoder: &stored) }
    }
}
