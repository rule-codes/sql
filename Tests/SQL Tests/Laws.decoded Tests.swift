import Byte
import IETF_RFC_9562
import ISO_9075_2
import SQL
import SQL_Test_Support
import Testing
import Time

@Suite struct `Laws.decoded Tests` {
    struct Loud: SQL.Query.Bindable, Equatable {
        let text: String

        init(text: String) { self.text = text }

        init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
            text = try decoder.decode(String.self) ?? "none"
            _ = try decoder.decode(Int64.self)
        }

        var parameter: ISO.`9075`.`2`.Value { .text(text.uppercased()) }

        var fragment: ISO.`9075`.`2`.Fragment { "upper(\(bind: text))" }
    }

    struct Cents: SQL.Query.Representable {
        let whole: Int

        init(output: Double) { whole = Int(output) }

        init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) { whole = try Int(decoder: &decoder) }

        var output: Double { Double(whole) }
    }

    enum Size: String, SQL.Query.Bindable { case small }

    struct Stuck: SQL.Query.Decoder {
        func decode(_: [Byte].Type) throws(SQL.Query.Decoding.Error) -> [Byte]? { nil }

        func decode(_: Double.Type) throws(SQL.Query.Decoding.Error) -> Double? { nil }

        func decode(_: Int64.Type) throws(SQL.Query.Decoding.Error) -> Int64? { 7 }

        func decode(_: String.Type) throws(SQL.Query.Decoding.Error) -> String? { nil }

        func decode(_: Time.Instant.Type) throws(SQL.Query.Decoding.Error) -> Time.Instant? { nil }

        func decode(_: IETF.RFC.`9562`.UUID.Type) throws(SQL.Query.Decoding.Error) -> IETF.RFC.`9562`.UUID? { nil }
    }

    @Test func `each value obeys the laws of a value that is bound`() throws {
        #expect([Int.min, 0, .max].flatMap(Laws.binding) == [])
        #expect([Int8.min, .max].flatMap(Laws.binding) == [])
        #expect([Int16.min, .max].flatMap(Laws.binding) == [])
        #expect([Int32.min, .max].flatMap(Laws.binding) == [])
        #expect([Int64.min, .max].flatMap(Laws.binding) == [])
        #expect([UInt8.min, .max].flatMap(Laws.binding) == [])
        #expect([UInt16.min, .max].flatMap(Laws.binding) == [])
        #expect([UInt32.min, .max].flatMap(Laws.binding) == [])
        #expect([UInt64.min, UInt64(Int64.max)].flatMap(Laws.binding) == [])
        #expect([Cardinal.zero, 7].flatMap(Laws.binding) == [])
        #expect([-1.5, 0.1, .greatestFiniteMagnitude].flatMap(Laws.binding) == [])
        #expect([Float(-1.5), 0.1].flatMap(Laws.binding) == [])
        #expect([true, false].flatMap(Laws.binding) == [])
        #expect(["", "é"].flatMap(Laws.binding) == [])
        #expect([[], [Byte(bitPattern: 0xFF)]].flatMap(Laws.binding) == [])
        #expect(Laws.binding(Laws.instant(60)) == [])
        #expect(Laws.binding(try IETF.RFC.`9562`.UUID("0190b8a4-8a4e-7d2e-9f1c-3b2a1d0e4f5a")) == [])
        #expect([nil, 7].flatMap(Laws.binding) == [])
        #expect(Laws.binding(Size.small) == [])
    }

    @Test func `each value obeys the laws of a value that is read`() {
        #expect(Laws.decoding(7, from: [.int(7)]) == [])
        #expect(Laws.decoding(nil as Int?, from: [.null]) == [])
        #expect(Laws.decoding(true, from: [.bool(true)]) == [])
        #expect(Laws.decoding(Chest.two, from: [.int(2), .text("two"), .text("heavy"), .int(4)]) == [])
        #expect(Laws.missing(Int.self))
        #expect(Laws.missing(String.self))
        #expect(Laws.missing(Size.self))
        #expect(Laws.missing(Chest.self, columns: 4))
        #expect(Laws.representation(Int.self, of: 7))
        #expect(Laws.representation(Cents.self, of: 7))
    }

    @Test func `a value that is written otherwise than it is read breaks the laws of a value`() {
        #expect(
            Laws.binding(Loud(text: "a")).map(\.law) == [
                "a value is written as the one parameter it binds",
                "a value comes back from the parameter it binds",
            ]
        )
        #expect(Laws.decoding(Loud(text: "a"), from: [.text("a")]).map(\.law) == ["a value is read from the columns that hold it"])
        #expect(!Laws.missing(Loud.self, columns: 2))
        #expect(!Laws.representation(Cents.self, of: 7.5))
    }

    @Test func `the decoder of a row obeys the laws of a decoder, and one that stays at a column breaks them`() {
        var decoder = SQL.Query.Decoding.Row(row: Laws.decoded)
        #expect(Laws.decoder(&decoder) == [])
        var short = SQL.Query.Decoding.Row(row: Laws.Stored(values: [.text("a")]))
        #expect(Laws.decoder(&short).map(\.law) == ["a decoder reads the columns of a row in their order"])
        var stuck = Stuck()
        #expect(
            Laws.decoder(&stuck).map(\.law) == [
                "a decoder reads a null integer as none, and goes on",
                "a decoder reads a text",
                "a decoder reads a double",
                "a decoder reads zero as false",
                "a decoder reads a null truth as none, and goes on",
                "a decoder reads bytes",
                "a decoder reads an instant",
                "a decoder reads a UUID",
                "a decoder reads an integer without a sign",
                "a decoder refuses a negative integer as one without a sign",
            ]
        )
    }
}
