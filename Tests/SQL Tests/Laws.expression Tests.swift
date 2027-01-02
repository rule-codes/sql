import ISO_9075_2
import SQL
import SQL_Test_Support
import Testing

@Suite struct `Laws.expression Tests` {
    struct Wide: SQL.Query.Expression {
        typealias QueryValue = Int

        static var _columnWidth: Cardinal { 2 }

        var fragment: ISO.`9075`.`2`.Fragment { "a" }

        var _allFragments: [ISO.`9075`.`2`.Fragment] { ["b"] }
    }

    struct Unnamed: SQL.Collation {
        var name: String { "" }

        var fragment: ISO.`9075`.`2`.Fragment { "NOCASE" }
    }

    @Test func `each kind of expression obeys the law of an expression`() {
        #expect(Laws.expression(7) == [])
        #expect(Laws.expression("a" as String?) == [])
        #expect(Laws.expression(nil as String?) == [])
        #expect(Laws.expression(SQL.Expression<Int>("1 + 1")) == [])
        #expect(Laws.expression(Chest.columns.name) == [])
        #expect(Laws.expression(Chest.columns) == [])
        #expect(Laws.expression(Chest.two) == [])
        #expect(Laws.expression(nil as Chest?) == [])
        #expect(Laws.expression(Slot(id: Slot.Key(shelf: "a", place: 1), chest: nil)) == [])
        #expect(Laws.expression(Chest.where { $0.id.eq(1) }) == [])
    }

    @Test func `an expression of another width breaks the law of an expression`() {
        #expect(
            Laws.expression(Wide()).map(\.law) == [
                "an expression has a fragment for each column it is wide",
                "an expression is written as its fragments, in their order",
            ]
        )
    }

    @Test func `each collation obeys the law of a collation, and one without a name breaks it`() {
        #expect(Laws.collation(SQL.Collations.Bytes()) == [])
        #expect(Laws.collation(SQL.Collations.Named("nl-NL")) == [])
        #expect(Laws.collation(Unnamed()).map(\.law) == ["a collation has a name", "a collation is written as its name"])
    }
}
