#if NIST_FIPS_180_4
    import Byte
    import IETF_RFC_4122
    import NIST_FIPS_180_4
    import SQL
    import Testing
    import Time

    enum `NIST.FIPS.180.4.Digest Tests` {}

    extension `NIST.FIPS.180.4.Digest Tests` {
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

            static let hex = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"

            @Test func `it binds as the digest's lowercase hex`() {
                let digest = NIST.FIPS.`180`.`4`.SHA256.digest([UInt8]("abc".utf8).map(Byte.init(bitPattern:)))
                #expect(digest.parameter == .text(Self.hex))
            }

            @Test func `stored text decodes to the digest it was written from`() throws {
                var decoder = Column(text: Self.hex)
                #expect(try NIST.FIPS.`180`.`4`.Digest(decoder: &decoder) == NIST.FIPS.`180`.`4`.Digest(hex: Self.hex))
            }

            @Test func `text that is no digest is refused`() {
                var corrupt = Column(text: "abc")
                #expect(throws: SQL.Query.Decoding.Error.self) { try NIST.FIPS.`180`.`4`.Digest(decoder: &corrupt) }
            }
        }
    }
#endif
