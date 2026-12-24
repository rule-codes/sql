#if IETF_RFC_9110
    import Byte
    import IETF_RFC_9562
    import IETF_RFC_9110
    import SQL
    import Testing
    import Time

    enum `IETF.RFC.9110.Message.Headers Tests` {}

    extension `IETF.RFC.9110.Message.Headers Tests` {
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

            static func headers() throws -> IETF.RFC.`9110`.Message.Headers {
                [
                    try .init(name: "Content-Type", value: "application/json"),
                    try .init(name: "X-Note", value: "a: b"),
                    try .init(name: "x-note", value: ""),
                ]
            }

            static let lines = "Content-Type: application/json\nX-Note: a: b\nx-note: "

            @Test func `they bind as their field lines, in their order`() throws {
                #expect(try Self.headers().parameter == .text(Self.lines))
                #expect(IETF.RFC.`9110`.Message.Headers().parameter == .text(""))
            }

            @Test func `stored field lines decode to the headers they were written from`() throws {
                var decoder = Column(text: Self.lines)
                #expect(try IETF.RFC.`9110`.Message.Headers(decoder: &decoder) == Self.headers())
                var empty = Column(text: "")
                #expect(try IETF.RFC.`9110`.Message.Headers(decoder: &empty).isEmpty)
            }

            @Test func `a name or a value that is no field's does not bind`() {
                for (name, value) in [("Bad Name", "x"), ("X-Note", "a\nX-Other: b")] {
                    let headers = IETF.RFC.`9110`.Message.Headers([.init(name: .init(unchecked: name), value: .init(unchecked: value))])
                    guard case .invalid = headers.parameter else {
                        Issue.record("\(name) was bound")
                        continue
                    }
                }
            }

            @Test func `a line that is no field is refused`() {
                for text in ["no colon", "Bad Name: x"] {
                    var corrupt = Column(text: text)
                    #expect(throws: SQL.Query.Decoding.Error.self) { try IETF.RFC.`9110`.Message.Headers(decoder: &corrupt) }
                }
            }
        }
    }
#endif
