import ISO_9075_3
import SQL
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Laws.transaction Tests` {
    enum Refusal: SQL.Failure, Equatable {
        case unavailable
        case rule

        init(_: ISO.`9075`.`3`.Error) { self = .unavailable }
    }

    struct Reading: SQL.Transaction {
        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Refusal) -> Int {
            try Refusal.database { () throws(ISO.`9075`.`3`.Error) in try SQL.Expression<Int>("SELECT 1").fetch.one(connection) ?? 0 }
        }
    }

    struct Refusing: SQL.Transaction {
        func run(_: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Refusal) { throw .rule }
    }

    @Test func `a transaction that answers from its rows obeys the law of a transaction`() async {
        let database = Answering { (_: String) throws(ISO.`9075`.`3`.Error) in [SQL.Row(["one": .int(1)])] }
        #expect(await Laws.transaction(Reading(), on: database) == [])
        #expect(await Laws.transaction(Refusing(), on: database) == [])
    }

    @Test func `a transaction that answers otherwise the second time breaks the law of a transaction`() async {
        let recording = SQL.Recording()
        recording.script([SQL.Row(["one": .int(1)])])
        #expect(await Laws.transaction(Reading(), on: recording).map(\.expected) == ["0"])
        #expect(recording.scopes == [.rollback, .rollback])
    }

    @Test func `a failure tells an error of the database from its own, and one that does not breaks the law`() async {
        #expect(await Laws.failure(.decoding("lost"), apartFrom: Refusal.rule) == [])
        #expect(await Laws.failure(.decoding("lost"), apartFrom: ISO.`9075`.`3`.Error.decoding("rule")) == [])
        #expect(await Laws.failure(.decoding("lost"), apartFrom: Refusal.unavailable).map(\.law) == ["an error of the database is no failure of the body"])
    }
}
