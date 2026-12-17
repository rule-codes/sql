import IETF_RFC_4122
import ISO_9075
import ISO_9075_Call_Level_Interface
import SQL
import SQL_Test_Support
import Testing
import Time

@Suite struct `SQL.Query.Decoding.Row Tests` {
    @Suite struct `Edge Case` {}
}

extension `SQL.Query.Decoding.Row Tests`.`Edge Case` {
    @Test func `a text column that is no instant is corrupted data, not a type mismatch`() {
        var decoder = SQL.Query.Decoding.Row(row: SQL.Recording.Row(["at": .text("not an instant")]))
        #expect(Self.corrupted { () throws(SQL.Query.Decoding.Error) in _ = try decoder.decode(Time.Instant.self) })
    }

    @Test func `a text column that is no UUID is corrupted data, not a type mismatch`() {
        var decoder = SQL.Query.Decoding.Row(row: SQL.Recording.Row(["reference": .text("not a UUID")]))
        #expect(Self.corrupted { () throws(SQL.Query.Decoding.Error) in _ = try decoder.decode(IETF.RFC.`4122`.UUID.self) })
    }

    @Test func `a value column gives an array with its nulls as it came`() throws {
        let array = ISO.`9075`.Value.array([.int(1), .null, .int(3)], of: .int)
        var decoder = SQL.Query.Decoding.Row(row: SQL.Recording.Row(["numbers": array]))
        #expect(try decoder.decode(ISO.`9075`.Value.self) == array)
    }

    static func corrupted(_ body: () throws(SQL.Query.Decoding.Error) -> Void) -> Bool {
        do throws(SQL.Query.Decoding.Error) {
            try body()
            return false
        } catch {
            guard case .dataCorrupted = error else { return false }
            return true
        }
    }
}
