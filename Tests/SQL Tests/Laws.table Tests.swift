import SQL
import SQL_Test_Support
import Testing

@Suite struct `Laws.table Tests` {
    enum Left: SQL.Alias {}
    enum Right: SQL.Alias {}
    enum Nameless: SQL.Alias { static let name = "" }
    enum Second { enum Left: SQL.Alias {} }

    @Test func `the tables a macro writes obey the laws of a table`() {
        #expect(Laws.table(of: Chest.one) == [])
        #expect(Laws.table(of: Chest.two) == [])
        #expect(Laws.table(of: Chest?.some(.two)) == [])
        #expect(Laws.table(of: Slot(id: Slot.Key(shelf: "a", place: 1), chest: nil)) == [])
        #expect(Laws.table(of: Frameset(lens: Lens(maker: "a", focal: 1), extra: nil, count: 2)) == [])
        #expect(Laws.table(of: Frameset(lens: Lens(maker: "a", focal: 1), extra: Lens(maker: "b", focal: 3), count: 2)) == [])
        let body = Body(lens: Lens(maker: "a", focal: 1), spare: nil, finish: .note("b"), weight: 3, code: "c")
        #expect(Laws.table(of: Camera(id: 1, body: body, backup: nil, finish: nil, label: "d")) == [])
        #expect(Laws.table(of: Camera(id: 1, body: body, backup: body, finish: .lens(Lens(maker: "e", focal: 5)), label: "d")) == [])
        #expect(Laws.key(of: Chest.one) == [])
        #expect(Laws.key(of: Slot(id: Slot.Key(shelf: "a", place: 1))) == [])
        #expect(Laws.draft(Chest.Draft.self, of: .two) == [])
        #expect(Laws.draft(Slot.Draft.self, of: Slot(id: Slot.Key(shelf: "a", place: 1))) == [])
    }

    @Test func `a table that reads another row than it writes breaks the laws of a table`() {
        let freight = Freight(id: 9, name: "one")
        #expect(
            Laws.table(of: freight).map(\.law) == [
                "a table is as wide as its columns",
                "a value is read from the columns that hold it",
                "a value is read from the columns that hold it",
            ]
        )
        #expect(Laws.key(of: freight).map(\.law) == ["the primary key of a row is what the row writes in the columns of its key"])
        #expect(Laws.draft(Freight.Draft.self, of: freight).map(\.law) == ["a draft of a row holds in name what the row holds", "a draft of a row holds in label what the row holds"])
    }

    @Test func `a mapping that loses a part of its value breaks the law of a mapping`() {
        #expect(Laws.mapping(Memo(name: .init(text: "one"), state: .open, body: "a", value: "b"), through: Memo.Record.self) == [])
        #expect(Laws.mapping(Memo(name: .init(text: "One"), state: .open, body: "a", value: "b"), through: Memo.Record.self).map(\.law) == ["a value comes back from its row"])
    }

    @Test func `two aliases with one name, or none, break the law of aliases`() {
        #expect(Laws.aliases(Left.self, Right.self) == [])
        #expect(Laws.aliases(Left.self, Second.Left.self).map(\.law) == ["two aliases of one statement have names of their own"])
        #expect(Laws.aliases(Left.self, Nameless.self).map(\.law) == ["an alias has a name"])
    }
}
