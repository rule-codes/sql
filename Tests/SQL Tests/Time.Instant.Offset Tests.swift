import Byte
import IETF_RFC_9562
import SQL
import Testing
import Time

enum `Time.Instant.Offset Tests` {}

extension `Time.Instant.Offset Tests` {
    struct Whole: SQL.Query.Decoder {
        var seconds: Int64?

        mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64? { seconds }
        mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant? { throw .typeMismatch(expected: "integer") }
        mutating func decode(_ columnType: IETF.RFC.`9562`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`9562`.UUID? { throw .typeMismatch(expected: "integer") }
    }

    @Suite struct Test {
        @Test func `It binds as the whole seconds since the Unix epoch, without the fraction`() {
            let instant = Time.Instant(_unchecked: (), secondsSinceUnixEpoch: 1_792_108_800, nanosecondFraction: 123_000_000)
            #expect(Time.Instant.Offset<Time.Epoch.Unix, Time.Second>(output: instant).parameter == .int(1_792_108_800))
        }

        @Test func `An instant whose count does not fit binds as invalid`() {
            let instant = Time.Instant(secondsSinceUnixEpoch: Int64.max)
            guard case .invalid = Time.Instant.Offset<Time.Epoch.Unix, Time.Nanosecond>(output: instant).parameter else {
                Issue.record("a count past Int64 is bound")
                return
            }
        }

        @Test func `A stored integer counts from its own epoch`() throws {
            var decoder = Whole(seconds: 0)
            #expect(try Time.Instant.Offset<Time.Epoch.NTP, Time.Second>(decoder: &decoder).output == Time.Epoch.NTP.instant)
        }

        @Test func `A stored integer decodes to the instant at that second`() throws {
            var decoder = Whole(seconds: 1_792_108_800)
            #expect(try Time.Instant.Offset<Time.Epoch.Unix, Time.Second>(decoder: &decoder).output == Time.Instant(secondsSinceUnixEpoch: 1_792_108_800))
        }

        @Test func `A stored integer past the instants there are is corrupted`() {
            var decoder = Whole(seconds: .min)
            #expect(throws: SQL.Query.Decoding.Error.dataCorrupted("\(Int64.min) as a count since an epoch")) {
                try Time.Instant.Offset<Time.Epoch.NTP, Time.Second>(decoder: &decoder)
            }
        }

        @Test func `A missing value is missing, and text is no integer`() {
            var missing = Whole(seconds: nil)
            #expect(throws: SQL.Query.Decoding.Error.self) { try Time.Instant.Offset<Time.Epoch.Unix, Time.Second>(decoder: &missing) }
            var text = `Time.Instant.Text Tests`.`Time.Instant.Text`.Timestamp(text: "2026-10-16")
            #expect(throws: SQL.Query.Decoding.Error.self) { try Time.Instant.Offset<Time.Epoch.Unix, Time.Second>(decoder: &text) }
        }
    }
}
