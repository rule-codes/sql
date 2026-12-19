#if IETF_RFC_3986
    import Byte
    import IETF_RFC_3986
    import IETF_RFC_4122
    import SQL
    import Testing
    import Time

    enum `IETF.RFC.3986.URI Tests` {}

    extension `IETF.RFC.3986.URI Tests` {
        @Suite struct `IETF.RFC.3986.URI` {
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

            @Test func `it binds as the URI's text`() throws {
                #expect(try IETF.RFC.`3986`.URI("https://example.com/a").queryBinding == .text("https://example.com/a"))
            }

            @Test func `stored text decodes to the URI it was written from`() throws {
                var decoder = Column(text: "https://example.com/a")
                #expect(try IETF.RFC.`3986`.URI(decoder: &decoder) == IETF.RFC.`3986`.URI("https://example.com/a"))
            }

            @Test func `text that is not a URI is refused, and a missing value is missing`() {
                var corrupt = Column(text: "not a uri")
                #expect(throws: SQL.Query.Decoding.Error.self) { try IETF.RFC.`3986`.URI(decoder: &corrupt) }
                var missing = Column(text: nil)
                #expect(throws: SQL.Query.Decoding.Error.self) { try IETF.RFC.`3986`.URI(decoder: &missing) }
            }
        }
    }
#endif
