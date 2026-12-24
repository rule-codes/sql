import Foundation
import IETF_RFC_9562
import ISO_9075_2
import SQL
import SQL_Foundation_Integration
import SQL_Test_Support
import Testing

private func row(_ value: ISO.`9075`.`2`.Value) -> SQL.Query.Decoding.Row<SQL.Row> {
    SQL.Query.Decoding.Row(row: SQL.Row(["value": value]))
}

@Suite struct `UUID+SQL.Query.Bindable Tests` {
    @Test func `a UUID is stored as an identifier and reads back`() throws {
        let uuid = try #require(UUID(uuidString: "123E4567-E89B-12D3-A456-426614174000"))
        guard case .uuid(let stored) = uuid.parameter else {
            Issue.record("not an identifier")
            return
        }
        #expect(String(stored).uppercased() == uuid.uuidString)
        var column = row(uuid.parameter)
        #expect(try UUID(decoder: &column) == uuid)
    }
}
