#if Slug
    import Byte
    import IETF_RFC_9562
    import ISO_9075_2
    import Slug
    import SQL
    import Testing
    import Time

    enum `Slug Tests` {}

    extension `Slug Tests` {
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

            @Test func `a decoder that knows only text gives a value as text`() throws {
                var column = Column(text: "a")
                #expect(try column.decode(ISO.`9075`.`2`.Value.self) == .text("a"))
                var absent = Column(text: nil)
                #expect(try absent.decode(ISO.`9075`.`2`.Value.self) == nil)
            }

            @Test func `it binds as the slug's text`() throws {
                #expect(Slug("a-walk")?.parameter == .text("a-walk"))
            }

            @Test func `stored text decodes to the slug it was written from`() throws {
                var decoder = Column(text: "a-walk")
                #expect(try Slug(decoder: &decoder) == Slug("a-walk"))
            }

            @Test func `text that is not a slug is refused, and a missing value is missing`() {
                var corrupt = Column(text: "A Walk")
                #expect(throws: SQL.Query.Decoding.Error.self) { try Slug(decoder: &corrupt) }
                var missing = Column(text: nil)
                #expect(throws: SQL.Query.Decoding.Error.self) { try Slug(decoder: &missing) }
            }
        }
    }
#endif
