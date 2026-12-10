import Byte
import IETF_RFC_4122
import SQL
import Testing
import Time

enum `Time.Instant.Seconds Tests` {}

extension `Time.Instant.Seconds Tests` {
    struct Whole: SQL.Query.Decoder {
        var seconds: Int64?

        mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64? { seconds }
        mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: IETF.RFC.`4122`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`4122`.UUID? { throw .typeMismatch(expected: "integer") }
    }

    @Suite struct Test {
        @Test func `It binds as the whole seconds since the Unix epoch, without the fraction`() {
            let instant = Time.Instant(_unchecked: (), secondsSinceUnixEpoch: 1_792_108_800, nanosecondFraction: 123_000_000)
            #expect(Time.Instant.Seconds(queryOutput: instant).queryBinding == .int(1_792_108_800))
        }

        @Test func `A stored integer decodes to the instant at that second`() throws {
            var decoder = Whole(seconds: 1_792_108_800)
            #expect(try Time.Instant.Seconds(decoder: &decoder).queryOutput == Time.Instant(secondsSinceUnixEpoch: 1_792_108_800))
        }

        @Test func `A missing value is missing, and text is no integer`() {
            var missing = Whole(seconds: nil)
            #expect(throws: SQL.Query.Decoding.Error.self) { try Time.Instant.Seconds(decoder: &missing) }
            var text = `Time.Instant.ISO8601Representation Tests`.`Time.Instant.ISO8601Representation`.Text(text: "2026-10-16")
            #expect(throws: SQL.Query.Decoding.Error.self) { try Time.Instant.Seconds(decoder: &text) }
        }
    }
}
