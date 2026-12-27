import Byte
import IETF_RFC_9562
import SQL
import Testing
import Time

enum `Time.Instant.Text Tests` {}

extension `Time.Instant.Text Tests` {
    @Suite struct `Time.Instant.Text` {
        struct Timestamp: SQL.Query.Decoder {
            var text: String?

            mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String? { text }
            mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]? { throw .typeMismatch(expected: "text") }
            mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double? { throw .typeMismatch(expected: "text") }
            mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64? { throw .typeMismatch(expected: "text") }
            mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64? { throw .typeMismatch(expected: "text") }
            mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool? { throw .typeMismatch(expected: "text") }
            mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant? { throw .typeMismatch(expected: "text") }
            mutating func decode(_ columnType: IETF.RFC.`9562`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`9562`.UUID? { throw .typeMismatch(expected: "text") }
        }

        static let instant = Time.Instant(_unchecked: (), secondsSinceUnixEpoch: 1_792_108_800, nanosecondFraction: 123_000_000)

        @Test func `it binds as the text a timestamp binding writes`() throws {
            let literal = try ISO.`9075`.`2`.Literal.timestamp(Self.instant)
            #expect(literal == "2026-10-16 00:00:00.123")
            #expect(Time.Instant.Text(output: Self.instant).parameter == .text(literal))
        }

        @Test func `an instant that has no text of a timestamp binds as invalid`() {
            guard case .invalid = Time.Instant.Text(output: Time.Instant(secondsSinceUnixEpoch: .max)).parameter else {
                Issue.record("an instant past the calendar is bound")
                return
            }
        }

        @Test func `stored text decodes to the instant it was written from`() throws {
            var decoder = Timestamp(text: "2026-10-16 00:00:00.123")
            #expect(try Time.Instant.Text(decoder: &decoder).output == Self.instant)
        }

        @Test func `text that is not a timestamp is refused, and a missing value is missing`() {
            var corrupt = Timestamp(text: "yesterday")
            #expect(throws: SQL.Query.Decoding.Error.self) { try Time.Instant.Text(decoder: &corrupt) }
            var missing = Timestamp(text: nil)
            #expect(throws: SQL.Query.Decoding.Error.self) { try Time.Instant.Text(decoder: &missing) }
        }
    }
}
