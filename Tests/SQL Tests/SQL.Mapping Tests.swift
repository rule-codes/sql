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

    @Test func `values answer their rows, in their order`() {
        let other = Memo(name: .init(text: "Two"), state: .open, body: "another", value: "")
        #expect([Memo.Record]([note, other]) == [Memo.Record(note), Memo.Record(other)])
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

private enum Refused: SQL.Failure, Equatable {
    case database(ISO.`9075`.`3`.Error)

    init(_ error: ISO.`9075`.`3`.Error) { self = .database(error) }
}

private struct Length: Equatable {
    struct Negative: Swift.Error {}

    let metres: Int

    static var stored: Optic<Int, Int, Self, Self>.Isomorphism.Partial<Negative, Never> {
        .init(
            forward: { stored throws(Negative) in
                guard stored >= 0 else { throw Negative() }
                return Length(metres: stored)
            },
            backward: { $0.metres }
        )
    }
}

@Table("lengths")
private struct Measured {
    let metres: Int
}

extension `SQL.Mapping Tests` {
    @Test func `the values of rows are thrown on as the failure asked for`() throws {
        let lost = Memo.Record(name: "one", state: "lost", since: note.since, body: "", value: "")
        #expect(try [Memo.Record(note)].values(as: Refused.self).map(\.body) == ["the body"])
        #expect(throws: Refused.database(.decoding("notes.current state cannot be read: lost"))) { try [lost].values(as: Refused.self) }
    }

    @Test func `a stored value that its conversion refuses is unreadable`() throws {
        let whole: (Length) -> Length = \.self
        let mapping = SQL.Mapping<Measured, Length>(Measured.init(metres:), value: whole) {
            SQL.Mapping<Measured, Length>.Field(\.metres, \.self, Length.stored)
        }
        #expect(try mapping.partial.forward(Measured(metres: 3)) == Length(metres: 3))
        #expect(throws: SQL.Unreadable(table: "lengths", column: "metres", stored: "-3")) { try mapping.partial.forward(Measured(metres: -3)) }
    }
}
