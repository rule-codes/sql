import Byte
import IETF_RFC_9562
import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Testing
import Time

@Suite struct `SQL.Query.Decoding.Row Tests` {
    @Suite struct `Edge Case` {}
}

extension `SQL.Query.Decoding.Row Tests`.`Edge Case` {
    @Test func `a text column that is no instant is corrupted data, not a type mismatch`() {
        var decoder = SQL.Query.Decoding.Row(row: SQL.Row(["at": .text("not an instant")]))
        #expect(Self.corrupted { () throws(SQL.Query.Decoding.Error) in _ = try decoder.decode(Time.Instant.self) })
    }

    @Test func `a text column that is no UUID is corrupted data, not a type mismatch`() {
        var decoder = SQL.Query.Decoding.Row(row: SQL.Row(["reference": .text("not a UUID")]))
        #expect(Self.corrupted { () throws(SQL.Query.Decoding.Error) in _ = try decoder.decode(IETF.RFC.`9562`.UUID.self) })
    }

    @Test func `a value column gives an array with its nulls as it came`() throws {
        let array = ISO.`9075`.`2`.Value.array([.int(1), .null, .int(3)], of: .int)
        var decoder = SQL.Query.Decoding.Row(row: SQL.Row(["numbers": array]))
        #expect(try decoder.decode(ISO.`9075`.`2`.Value.self) == array)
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

extension `SQL.Query.Decoding.Row Tests` {
    static func read<Value: SQL.Query.Decodable>(_ type: Value.Type, _ value: ISO.`9075`.`2`.Value) throws(SQL.Query.Decoding.Error) -> Value {
        var decoder = SQL.Query.Decoding.Row(row: SQL.Row(["value": value]))
        return try Value(decoder: &decoder)
    }

    @Test func `a decimal is read as a real, an integer or its text`() throws {
        #expect(try Self.read(Double.self, .decimal("1.5")) == 1.5)
        #expect(try Self.read(Int64.self, .decimal("15")) == 15)
        #expect(try Self.read(String.self, .decimal("1.50")) == "1.50")
    }

    @Test func `a boolean is read as one or zero, and an identifier as its lowercase text`() throws {
        #expect(try Self.read(Int64.self, .bool(true)) == 1)
        #expect(try Self.read(Int64.self, .bool(false)) == 0)
        let text = "123e4567-e89b-12d3-a456-426614174000"
        #expect(try Self.read(String.self, .uuid(IETF.RFC.`9562`.UUID(text))) == text)
    }

    @Test func `a value of another kind is a mismatch that names the type, the column and the value`() {
        let blob = ISO.`9075`.`2`.Value.blob([])
        func mismatch(_ type: String, _ value: ISO.`9075`.`2`.Value) -> SQL.Query.Decoding.Error {
            .typeMismatch(expected: "\(type) in column 0, found \(value)")
        }
        #expect(throws: mismatch("Array<Byte>", .int(1))) { try Self.read([Byte].self, .int(1)) }
        #expect(throws: mismatch("Double", blob)) { try Self.read(Double.self, blob) }
        #expect(throws: mismatch("Int64", blob)) { try Self.read(Int64.self, blob) }
        #expect(throws: mismatch("String", blob)) { try Self.read(String.self, blob) }
        #expect(throws: mismatch("Bool", blob)) {
            var decoder = SQL.Query.Decoding.Row(row: SQL.Row(["value": blob]))
            return try decoder.decode(Bool.self)
        }
        #expect(throws: mismatch("Instant", blob)) { try Self.read(Time.Instant.self, blob) }
        #expect(throws: mismatch("UUID", blob)) { try Self.read(IETF.RFC.`9562`.UUID.self, blob) }
    }

    @Test func `a null in a column that must hold a value is a missing column`() {
        #expect(throws: SQL.Query.Decoding.Error.missingRequiredColumn) { try Self.read([Byte].self, .null) }
        #expect(throws: SQL.Query.Decoding.Error.missingRequiredColumn) { try Self.read(Double.self, .null) }
        #expect(throws: SQL.Query.Decoding.Error.missingRequiredColumn) { try Self.read(Int64.self, .null) }
        #expect(throws: SQL.Query.Decoding.Error.missingRequiredColumn) { try Self.read(UInt64.self, .null) }
        #expect(throws: SQL.Query.Decoding.Error.missingRequiredColumn) { try Self.read(String.self, .null) }
        #expect(throws: SQL.Query.Decoding.Error.missingRequiredColumn) { try Self.read(Time.Instant.self, .null) }
        #expect(throws: SQL.Query.Decoding.Error.missingRequiredColumn) { try Self.read(IETF.RFC.`9562`.UUID.self, .null) }
    }

    @Test func `a column past the last is corrupted data`() throws {
        var decoder = SQL.Query.Decoding.Row(row: SQL.Row(["value": .int(1)]))
        #expect(try decoder.decode(Int64.self) == 1)
        let error = #expect(throws: SQL.Query.Decoding.Error.self) { try decoder.decode(Int64.self) }
        guard case .dataCorrupted(let text) = error else {
            Issue.record("a missing column is not corrupted data")
            return
        }
        #expect(text.contains("no column at 1"))
    }
}
