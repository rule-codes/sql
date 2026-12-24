import Byte
import Foundation
import ISO_9075_2
import SQL
import SQL_Foundation_Integration
import SQL_Test_Support
import Testing

private func row(_ value: ISO.`9075`.`2`.Value) -> SQL.Query.Decoding.Row<SQL.Row> {
    SQL.Query.Decoding.Row(row: SQL.Row(["value": value]))
}

@Suite struct `Data+SQL.Query.Bindable Tests` {
    @Test func `data is stored as its bytes and reads back`() throws {
        let data = Data([0, 127, 255])
        guard case .blob(let bytes) = data.parameter else {
            Issue.record("not a blob")
            return
        }
        #expect(bytes.map(\.bitPattern) == [0, 127, 255])
        var stored = row(data.parameter)
        #expect(try Data(decoder: &stored) == data)
    }
}
