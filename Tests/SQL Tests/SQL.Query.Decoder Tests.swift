import Byte
import IETF_RFC_9562
import SQL
import Testing
import Time

@Suite struct `SQL.Query.Decoder Tests` {
    struct Integer: SQL.Query.Decoder {
        var value: Int64?

        mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64? { value }
        mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: IETF.RFC.`9562`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`9562`.UUID? { throw .typeMismatch(expected: "integer") }
    }

    @Test func `an unsigned integer is read from a signed one that is not negative`() throws {
        var decoder = Integer(value: 7)
        #expect(try decoder.decode(UInt64.self) == 7)
        var missing = Integer(value: nil)
        #expect(try missing.decode(UInt64.self) == nil)
        var negative = Integer(value: -1)
        #expect(throws: SQL.Query.Decoding.Error.self) { try negative.decode(UInt64.self) }
    }

    @Test func `a boolean is whether the integer is not zero`() throws {
        var zero = Integer(value: 0)
        #expect(try zero.decode(Bool.self) == false)
        var other = Integer(value: 2)
        #expect(try other.decode(Bool.self) == true)
        var missing = Integer(value: nil)
        #expect(try missing.decode(Bool.self) == nil)
    }
}
