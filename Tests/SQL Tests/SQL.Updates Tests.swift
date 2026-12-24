import ISO_9075_2
import SQL
import SQL_Macros
import Testing

@Selection
struct Frameset: Equatable {
    var lens: Lens
    var extra: Lens?
    var count: Int
}

@Table
struct Kit {
    let id: Int
    var name: String
    var set: Frameset
    var spare: Frameset?
}

private func sql(_ statement: some SQL.Statement) throws -> String {
    try Numbered().render(statement.query).sql
}

@Suite struct `SQL.Updates Tests` {
    @Test func `a column is set from an expression over its own value`() throws {
        #expect(try sql(Kit.update { $0.name = $0.name.upper() }) == "UPDATE \"kit\"\nSET \"name\" = upper(\"kit\".\"name\")")
        #expect(try sql(Kit.update { $0.name += "x" }).contains("|| "))
        #expect(try sql(Kit.update { $0.set.count = $0.set.count }) == "UPDATE \"kit\"\nSET \"count\" = \"kit\".\"count\"")
        #expect(try sql(Kit.update { $0.set.count += #bind(1) }) == "UPDATE \"kit\"\nSET \"count\" = (\"kit\".\"count\") + ($1)")
    }

    @Test func `a column of a nested group is set through the groups that hold it`() throws {
        #expect(try sql(Kit.update { $0.set.lens.focal = 35 }) == "UPDATE \"kit\"\nSET \"focal\" = $1")
        #expect(try sql(Kit.update { $0.set.extra.focal = #bind(35) }) == "UPDATE \"kit\"\nSET \"focal\" = $1")
        #expect(try sql(Kit.update { $0.spare.count = #bind(2) }) == "UPDATE \"kit\"\nSET \"count\" = $1")
    }

    @Test func `a whole group is set from a value`() throws {
        let lens = Lens(maker: "a", focal: 35)
        let nested = Kit.update { row in
            var set = row.set
            set.lens = lens
            row.set = set
        }
        #expect(try sql(nested) == "UPDATE \"kit\"\nSET \"maker\" = $1, \"focal\" = $2")
        let whole = "UPDATE \"kit\"\nSET \"maker\" = $1, \"focal\" = $2, \"maker\" = NULL, \"focal\" = NULL, \"count\" = $3"
        #expect(try sql(Kit.update { $0.set = Frameset(lens: lens, extra: nil, count: 1) }) == whole)
        #expect(try sql(Kit.update { $0.spare = Frameset(lens: lens, extra: nil, count: 1) }) == whole)
        #expect(
            try sql(Kit.update { $0.spare = nil }) == "UPDATE \"kit\"\nSET \"maker\" = NULL, \"focal\" = NULL, \"maker\" = NULL, \"focal\" = NULL, \"count\" = NULL"
        )
    }

    @Test func `an update of the row's columns that are not its key`() throws {
        #expect(try sql(Kit.update { $0.name = "a" }.where { $0.id.eq(1) }) == "UPDATE \"kit\"\nSET \"name\" = $1\nWHERE ((\"kit\".\"id\") = ($2))")
    }
}
