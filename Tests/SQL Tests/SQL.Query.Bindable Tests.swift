import Byte
import IETF_RFC_9562
import ISO_9075_2
import SQL
import SQL_Test_Support
import Testing
import Time

private enum Colour: String, SQL.Query.Representable, SQL.Query.Bindable, SQL.Query.Decodable {
    case red
}

private struct Code: LosslessStringConvertible, SQL.Query.Representable, SQL.Query.Bindable, SQL.Query.Decodable {
    let number: Int

    init?(_ description: String) {
        guard let number = Int(description) else { return nil }
        self.number = number
    }

    var description: String { String(number) }
}

private func read<T: SQL.Query.Decodable>(_ type: T.Type, _ value: ISO.`9075`.`2`.Value) throws(SQL.Query.Decoding.Error) -> T {
    var row = SQL.Query.Decoding.Row(row: SQL.Row(["value": value]))
    return try T(decoder: &row)
}

@Suite struct `SQL.Query.Bindable Tests` {
    @Test func `every integer width binds as an integer and reads back`() throws {
        #expect(Int8(-8).parameter == .int(-8))
        #expect(Int16(-16).parameter == .int(-16))
        #expect(Int32(-32).parameter == .int(-32))
        #expect(Int64(-64).parameter == .int(-64))
        #expect(UInt8(8).parameter == .int(8))
        #expect(UInt16(16).parameter == .int(16))
        #expect(UInt32(32).parameter == .int(32))
        #expect(try read(Int8.self, .int(-8)) == -8)
        #expect(try read(Int16.self, .int(-16)) == -16)
        #expect(try read(Int32.self, .int(-32)) == -32)
        #expect(try read(UInt.self, .int(1)) == 1)
        #expect(try read(UInt8.self, .int(8)) == 8)
        #expect(try read(UInt16.self, .int(16)) == 16)
        #expect(try read(UInt32.self, .int(32)) == 32)
        #expect(try read(UInt64.self, .int(64)) == 64)
        #expect(try read(Int.self, .int(.min)) == .min)
        #expect(try read(Int8.self, .int(-128)) == -128)
        #expect(try read(Int8.self, .int(127)) == 127)
        #expect(try read(UInt8.self, .int(0)) == 0)
        #expect(try read(UInt8.self, .int(255)) == 255)
    }

    @Test func `an integer outside the width it is read as is an overflow`() {
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Int8.self, .int(128)) }
        #expect(throws: SQL.Query.Decoding.Error.overflow("-129 as Int8")) { try read(Int8.self, .int(-129)) }
        #expect(throws: SQL.Query.Decoding.Error.overflow("-1 as UInt64")) { try read(UInt.self, .int(-1)) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Int16.self, .int(40000)) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Int32.self, .int(1 << 40)) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(UInt8.self, .int(256)) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(UInt16.self, .int(70000)) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(UInt32.self, .int(1 << 40)) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(UInt64.self, .int(-1)) }
    }

    @Test func `reals, bytes, instants and identifiers bind and read back`() throws {
        let bytes = "a".utf8.map(Byte.init(bitPattern:))
        #expect(bytes.parameter == .blob(bytes))
        #expect(Float(1.5).parameter == .double(1.5))
        #expect(try read([Byte].self, .blob(bytes)) == bytes)
        #expect(try read([Byte].self, .text("a")) == bytes)
        #expect(try read(Double.self, .int(2)) == 2)
        #expect(try read(Float.self, .double(1.5)) == 1.5)

        let uuid = try IETF.RFC.`9562`.UUID("123e4567-e89b-12d3-a456-426614174000")
        #expect(uuid.parameter == .uuid(uuid))
        #expect(try read(IETF.RFC.`9562`.UUID.self, .uuid(uuid)) == uuid)
        #expect(try read(IETF.RFC.`9562`.UUID.self, .text("123e4567-e89b-12d3-a456-426614174000")) == uuid)
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(IETF.RFC.`9562`.UUID.self, .text("no")) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Time.Instant.self, .text("no")) }
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Time.Instant.self, .int(1)) }
    }

    @Test func `a type with a raw value or a text form is stored as it`() throws {
        #expect(Colour.red.parameter == .text("red"))
        #expect(try read(Colour.self, .text("red")) == .red)
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Colour.self, .text("blue")) }
        #expect(Code("7")?.parameter == .text("7"))
        #expect(try read(Code.self, .text("7")).number == 7)
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Code.self, .text("seven")) }
    }

    @Test func `a column of a raw value is stored as the raw value`() throws {
        typealias Raw = Colour.RawRepresentation
        #expect(Raw(output: .red).parameter == .text("red"))
        #expect(try read(Raw.self, .text("red")).output == .red)
        #expect(throws: SQL.Query.Decoding.Error.self) { try read(Raw.self, .text("blue")) }
    }

    @Test func `a value without a JSON form of its own is written to and read from JSON as it is`() throws {
        #expect(try Numbered().render(String._queryFragment(jsonDecoding: "x")).sql == "x")
        #expect(try Numbered().render(String?._queryFragment(jsonDecoding: "x")).sql == "x")
        #expect(try Numbered().render(Bool?._queryFragment(jsonEncoding: "x")).sql == Numbered().render(Bool._queryFragment(jsonEncoding: "x")).sql)
    }
}
