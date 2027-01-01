import Cardinal
import ISO_9075_3
import SQL
import SQL_Revision
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

enum `SQL.Revision Tests` {}

extension `SQL.Revision Tests` {
    enum Refusal: SQL.Failure, Equatable {
        case database(ISO.`9075`.`3`.Error)

        init(_ error: ISO.`9075`.`3`.Error) { self = .database(error) }
    }

    struct Answer: SQL.Transaction {
        typealias Failure = Refusal

        let value: Int

        func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Refusal) -> Int { value }
    }

    static func number(_ value: Int64) -> [SQL.Row] { [SQL.Row(["number": .int(value)])] }

    @Suite(.hang) struct Test {
        @Test func `Creating a revision makes its table with one row at zero`() async throws {
            let database = SQL.Recording()
            try await database.write { connection throws(ISO.`9075`.`3`.Error) in
                try SQL.Revision().create(in: connection)
            }
            #expect(
                database.executed.map(\.sql) == [
                    #"CREATE TABLE "_sql_revision" ("number" BIGINT NOT NULL)"#,
                    #"INSERT INTO "_sql_revision" ("number") VALUES (0)"#,
                ]
            )
        }

        @Test func `A write that holds a revision keeps its number and one that moves it adds one`() async throws {
            let database = SQL.Recording()
            let revision = SQL.Revision()
            #expect(try await database.write(Answer(value: 1), holding: revision) == 1)
            #expect(try await database.write(Answer(value: 2), moving: revision) == 2)
            #expect(
                database.executed.map(\.sql) == [
                    #"UPDATE "_sql_revision" SET "number" = "number""#,
                    #"UPDATE "_sql_revision" SET "number" = "number" + 1"#,
                ]
            )
            #expect(database.scopes == [.write, .write])
        }

        @Test func `A transaction inside a write holds or moves the revision before its own work`() async throws {
            let database = SQL.Recording()
            let revision = SQL.Revision()
            let values = try await database.write(as: Refusal.self) { connection throws(ISO.`9075`.`3`.Error) -> [Int] in
                do throws(Refusal) {
                    return [
                        try Answer(value: 1).run(connection, holding: revision),
                        try Answer(value: 2).run(connection, moving: revision),
                    ]
                } catch {
                    throw .decoding("\(error)")
                }
            }
            #expect(values == [1, 2])
            #expect(
                database.executed.map(\.sql) == [
                    #"UPDATE "_sql_revision" SET "number" = "number""#,
                    #"UPDATE "_sql_revision" SET "number" = "number" + 1"#,
                ]
            )
            #expect(database.scopes == [.write])
        }

        @Test(arguments: [[SQL.Row](), [SQL.Row(["number": .text("1")])], [SQL.Row(["number": .int(-1)])]])
        func `A revision that is not one row of one cardinal is a decoding error`(_ rows: [SQL.Row]) async {
            let database = SQL.Recording()
            database.script(rows)
            await #expect(throws: (any Swift.Error).self) {
                try await database.read { connection throws(ISO.`9075`.`3`.Error) in
                    try SQL.Revision().number(in: connection)
                }
            }
        }

        @Test func `A memo reads again only after the revision moves`() async throws {
            let database = SQL.Recording()
            let memo = SQL.Revision.Memo<String>(revision: SQL.Revision())
            database.script(number(1))
            database.script(number(1))
            #expect(try await memo.value(of: Answer(value: 1), for: "key", in: database) == 1)
            database.script(number(1))
            #expect(try await memo.value(of: Answer(value: 2), for: "key", in: database) == 1)
            database.script(number(2))
            database.script(number(2))
            #expect(try await memo.value(of: Answer(value: 3), for: "key", in: database) == 3)
            #expect(database.scopes.count == 5)
        }

        @Test func `A pinned memo asks for the number once`() async throws {
            let database = SQL.Recording()
            let memo = SQL.Revision.Memo<String>(revision: SQL.Revision())
            let pin = SQL.Revision.Pin()
            #expect(pin.number == nil)
            database.script(number(4))
            database.script(number(4))
            #expect(try await memo.value(of: Answer(value: 1), for: "key", in: database, pinned: pin) == 1)
            #expect(try await memo.value(of: Answer(value: 2), for: "key", in: database, pinned: pin) == 1)
            #expect(pin.number == 4)
            #expect(pin.keep(5) == 4)
            #expect(database.scopes.count == 2)
        }

        @Test func `A memo whose database fails throws the transaction's failure`() async {
            let database = SQL.Recording()
            let memo = SQL.Revision.Memo<String>(revision: SQL.Revision())
            database.fail(.decoding("refused"))
            await #expect(throws: Refusal.database(.decoding("refused"))) {
                try await memo.value(of: Answer(value: 1), for: "key", in: database)
            }
        }
    }
}
