import ISO_9075_2
import SQL_Macros
import SQL_Test_Support
import Testing

@testable import SQL

@Suite struct `SQL.Held Tests` {
    @Table("accounts")
    struct Account {
        let id: Int
        var taken: Int
    }

    struct Lockless: ISO.`9075`.`2`.Dialect {
        func placeholder(_ position: Ordinal) -> String { "?" }
        var hold: String { "" }
    }

    @Test func `a held select ends in the clause that holds its rows`() throws {
        let held = Account.where { $0.id.eq(1) }.held()
        #expect(
            try Lockless().render(held.query).sql
                == """
                SELECT "accounts"."id", "accounts"."taken"
                FROM "accounts"
                WHERE (("accounts"."id") = (?))
                """
        )
        #expect(held.query.debugDescription.hasSuffix(" FOR UPDATE"))
    }

    @Test func `a held select of columns keeps its order and its limit before the clause`() {
        let held = Account.order(by: \.id).limit(1).select { $0.taken }.held()
        #expect(
            held.query.debugDescription
                == """
                SELECT "accounts"."taken"
                FROM "accounts"
                ORDER BY "accounts"."id"
                LIMIT 1 FOR UPDATE
                """
        )
    }

    @Test func `a bound goes before the clause`() {
        #expect(Account.order(by: \.id).held().query(maximum: 2).debugDescription.hasSuffix("LIMIT 3 FOR UPDATE"))
    }

    @Test func `a select with no rows holds none`() {
        #expect(Account.none.held().query.isEmpty)
        #expect(Account.none.held().query(maximum: 2).isEmpty)
    }

    @Test func `a select that merges rows is refused on every engine`() {
        #expect(throws: ISO.`9075`.`2`.Value.Failure.self) { try Lockless().render(Account.distinct().held().query) }
        #expect(throws: ISO.`9075`.`2`.Value.Failure.self) { try Lockless().render(Account.group(by: \.taken).held().query) }
    }
}
