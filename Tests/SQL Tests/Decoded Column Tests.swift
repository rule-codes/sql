import ISO_9075_2
import SQL
import SQL_Macros
import Testing

struct Packed: SQL.Query.Representable, SQL.Query.Bindable, SQL.Query.Decodable {
    var output: String

    init(output: String) { self.output = output }

    init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        self.init(output: try String(decoder: &decoder))
    }

    var parameter: ISO.`9075`.`2`.Value { .text(output) }

    static func fragment(decoding fragment: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment { "unpack(\(fragment))" }
}

@Table
struct Parcel: Equatable {
    let id: Int
    @Column(as: Packed.self) var content: String
}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `Decoded Column Tests` {
    let columns = "SELECT \"parcel\".\"id\", unpack(\"parcel\".\"content\")"

    @Test func `every way to select a table reads its columns decoded`() throws {
        #expect(try sql(Parcel.select { ($0.id, $0.content) }).hasPrefix(columns))
        #expect(try sql(Parcel.all).hasPrefix(columns))
        #expect(try sql(Parcel.join(Reminder.all) { $0.id.eq($1.id) }).hasPrefix(columns))
        #expect(try sql(Reminder.join(Parcel.all) { $0.id.eq($1.id) }).contains("unpack(\"parcel\".\"content\")"))
        #expect(
            try sql(
                Parcel.newest {
                    $0.id
                } by: {
                    $0.id
                }
            ).contains("unpack(")
        )
    }

    @Test func `a filter reads the column as it is stored`() throws {
        #expect(try sql(Parcel.where { $0.content.eq(#bind("a", as: Packed.self)) }).hasSuffix("WHERE ((\"parcel\".\"content\") = ($1))"))
    }

    @Test func `a value is read through the path of its column`() {
        #expect(Parcel(id: 1, content: "a")[keyPath: Parcel.columns.content.keyPath] == "a")
    }
}
