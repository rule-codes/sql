#if Decimal
    import Byte
    import IETF_RFC_9562
    import Decimal
    import SQL
    import Testing
    import Time

    enum `Decimal.Format128 Tests` {}

    extension `Decimal.Format128 Tests` {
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
                mutating func decode(_ columnType: IETF.RFC.`9562`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`9562`.UUID? { throw .typeMismatch(expected: "text") }
            }

            @Test func `it binds as the decimal's plain text`() throws {
                #expect(try Decimal.Format128.text("1499.50".utf8.span).parameter == .text("1499.50"))
            }

            @Test func `stored text decodes to the decimal it was written from`() throws {
                var decoder = Column(text: "1499.50")
                #expect(try Decimal.Format128(decoder: &decoder) == (try Decimal.Format128.text("1499.50".utf8.span)))
            }

            @Test func `text that is no decimal is refused`() {
                var corrupt = Column(text: "about 1500")
                #expect(throws: SQL.Query.Decoding.Error.self) { try Decimal.Format128(decoder: &corrupt) }
            }
        }
    }
#endif
