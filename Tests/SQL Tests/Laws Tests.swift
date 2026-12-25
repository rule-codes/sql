import ISO_9075_11
import SQL_Test_Support
import Testing

@Suite struct `Laws Tests` {
    @Test func `a recorded schema holds with the line endings of either system`() {
        let tables = [ISO.`9075`.`11`.Schema.Table(name: "a", columns: []), ISO.`9075`.`11`.Schema.Table(name: "b", columns: [])]
        let schema = ISO.`9075`.`11`.Schema(tables: tables)
        let windows = schema.description.split(separator: "\n", omittingEmptySubsequences: false).joined(separator: "\r\n")
        #expect(Laws.violations(of: schema, snapshot: schema.description) == [])
        #expect(Laws.violations(of: schema, snapshot: windows) == [])
    }
}
