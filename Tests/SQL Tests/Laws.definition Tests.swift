import SQL
import SQL_Test_Support
import Testing

@Suite struct `Laws.definition Tests` {
    @Test func `the columns a macro writes obey the laws of columns`() {
        #expect(Laws.definition(Chest.columns) == [])
        #expect(Laws.definition(Chest.Draft.columns) == [])
        #expect(Laws.definition(Slot.columns) == [])
        #expect(Laws.definition(Chest?.columns) == [])
        #expect(Laws.key(of: Chest.columns) == [])
        #expect(Laws.key(of: Slot.columns) == [])
        #expect(Laws.selection(Chest.Columns(id: 1, name: "a", note: nil as String?, size: 2)) == [])
        #expect(Laws.column(Chest.columns.id, of: .one) == [])
        #expect(Laws.column(Chest.columns.note, of: .one) == [])
        #expect(Laws.column(Chest.columns.note, of: .two) == [])
        #expect(Laws.column(Chest.columns.size, of: .two) == [])
        #expect(Laws.column(Slot.columns.id.place, of: Slot(id: Slot.Key(shelf: "a", place: 1))) == [])
        #expect(Laws.writing(to: Chest.columns.name) == [])
    }

    @Test func `a definition that repeats a column and writes none breaks the law of a definition`() {
        #expect(
            Laws.definition(Freight.columns).map(\.law) == [
                "a definition names each column once",
                "a definition writes the columns that are writable, in their order",
            ]
        )
    }

    @Test func `a key that is no column of its table breaks the law of a key`() {
        #expect(Laws.key(of: Freight.columns).map(\.law) == ["a primary key is made of columns of its table"])
    }

    @Test func `a selection that leaves a column out breaks the law of a selection`() {
        #expect(Laws.selection(Freight.Selection()).map(\.actual) == ["1"])
    }

    @Test func `a column that its table does not state, or reads elsewhere, breaks the law of a column`() {
        let missing = SQL.Columns.Stored<Chest, Int>("number", keyPath: \Chest.id)
        #expect(
            Laws.column(missing, of: .one).map(\.law) == [
                "a column is written as its table states it",
                "a column reads from a row the value its table writes there",
            ]
        )
        #expect(Laws.writing(to: missing).map(\.law) == ["a column that is writable is one its table writes"])
        let elsewhere = SQL.Columns.Stored<Chest, Int>("size", keyPath: \Chest.id)
        #expect(Laws.column(elsewhere, of: .one).map(\.law) == ["a column reads from a row the value its table writes there"])
        #expect(Laws.writing(to: elsewhere).count == 1)
    }
}
