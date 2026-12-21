#if ISO_4217
    import Byte
    import IETF_RFC_4122
    import ISO_4217
    import SQL
    import Testing
    import Time

    enum `ISO.4217.Code Tests` {}

    extension `ISO.4217.Code Tests` {
        @Suite struct Unit {
            struct Column: SQL.Query.Decoder {
                var text: String?

                mutating func decode(_ columnType: String.Type) throws(SQL.Query.Decoding.Error) -> String? { text }
                mutating func decode(_ columnType: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]? { throw .typeMismatch(expected: "text") }
                mutating func decode(_ columnType: Double.Type) throws(SQL.Query.Decoding.Error) -> Double? { throw .typeMismatch(expected: "text") }
                mutating func decode(_ columnType: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64? { throw .typeMismatch(expected: "text") }
                mutating func decode(_ columnType: UInt64.Type) throws(SQL.Query.Decoding.Error) -> UInt64? { throw .typeMismatch(expected: "text") }
                mutating func decode(_ columnType: Bool.Type) throws(SQL.Query.Decoding.Error) -> Bool? { throw .typeMismatch(expected: "text") }
                mutating func decode(_ columnType: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant? { throw .typeMismatch(expected: "text") }
                mutating func decode(_ columnType: IETF.RFC.`4122`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`4122`.UUID? { throw .typeMismatch(expected: "text") }
            }

            @Test func `it binds as the code's text`() throws {
                #expect(try ISO.`4217`.Code("EUR").parameter == .text("EUR"))
            }

            @Test func `stored text decodes to the code it was written from`() throws {
                var decoder = Column(text: "EUR")
                #expect(try ISO.`4217`.Code(decoder: &decoder) == (try ISO.`4217`.Code("EUR")))
            }

            @Test func `text that is no code is refused`() {
                var corrupt = Column(text: "EURO")
                #expect(throws: SQL.Query.Decoding.Error.self) { try ISO.`4217`.Code(decoder: &corrupt) }
            }
        }
    }
#endif
