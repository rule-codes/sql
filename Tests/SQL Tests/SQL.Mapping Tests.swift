import ISO_9075_2
import ISO_9075_3
import Optic
import SQL
import SQL_Macros
import Testing
import Time

struct Memo: Equatable {
    enum State: String { case open, closed }
    struct Name: Equatable { let text: String }

    let name: Name
    let state: State
    let since: Time.Instant
    let body: String
    let value: String

    init(name: Name, state: State, since: Time.Instant? = nil, body: String, value: String) {
        self.name = name
        self.state = state
        self.since = since ?? .init(secondsSinceUnixEpoch: 0)
        self.body = body
        self.value = value
    }
}

extension Memo.Name {
    static var lowercased: Optic<String, String, Self, Self>.Isomorphism.Partial<Never, Never> {
        .init(forward: { .init(text: $0) }, backward: { $0.text.lowercased() })
    }
}

extension Memo {
    @Table("notes")
    @Mapped(Memo.self)
    struct Record: Equatable {
        @Convert(Memo.Name.lowercased) let name: String
        @Column("current state") let state: String
        let since: Time.Instant
        let body: String
        let value: String
    }
}

@Suite struct `SQL.Mapping Tests` {
    let note = Memo(name: .init(text: "One"), state: .closed, since: .init(secondsSinceUnixEpoch: 60), body: "the body", value: "the value")

    @Test func `each field goes to its own column, and back`() throws {
        let row = Memo.Record(note)
        #expect(row == .init(name: "one", state: "closed", since: .init(secondsSinceUnixEpoch: 60), body: "the body", value: "the value"))
        #expect(try row.value() == Memo(name: .init(text: "one"), state: .closed, since: note.since, body: "the body", value: "the value"))
    }

    @Test func `an unreadable row names its table, its column and what it held`() {
        let row = Memo.Record(name: "one", state: "lost", since: note.since, body: "", value: "")
        #expect(throws: SQL.Unreadable(table: "notes", column: "current state", stored: "lost")) { try row.value() }
    }

    @Test func `rows answer their values, in their order`() throws {
        let other = Memo.Record(name: "two", state: "open", since: note.since, body: "another", value: "")
        #expect(try [Memo.Record(note), other].values().map(\.body) == ["the body", "another"])
    }

    @Test func `one unreadable row fails the values of all`() {
        let lost = Memo.Record(name: "one", state: "lost", since: note.since, body: "", value: "")
        #expect(throws: ISO.`9075`.`3`.Error.decoding("notes.current state cannot be read: lost")) { try [Memo.Record(note), lost].values() }
    }

    @Test func `the columns body and value stay usable in a query`() {
        let query = Memo.Record.where { $0.body.eq("a") && $0.value.eq("b") }.select { ($0.body, $0.value) }
        #expect("\(query.query)".contains("body"))
    }

    @Test func `an unreadable value that is no column is named by its path`() {
        let error = SQL.Unreadable(\Memo.Record.name.count, 3)
        #expect(error.table == "notes")
        #expect(error.column.contains("Record.name."))
        #expect(error.stored == "3")
    }
}
