import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Testing

@Suite(.timeLimit(.minutes(1))) struct `Savepoint Tests` {
    struct Refused: Swift.Error, Equatable {}

    @Test func `a savepoint that commits is released`() async throws {
        let database = SQL.Recording()
        try await database.write { connection throws(ISO.`9075`.`3`.Error) in
            do throws(ISO.`9075`.`3`.Failure<Never>) { try connection.savepoint { .commit } } catch { throw .execution("\(error)") }
        }
        #expect(database.executed.map(\.sql) == [#"SAVEPOINT "sql_scope""#, #"RELEASE SAVEPOINT "sql_scope""#])
    }

    @Test func `a savepoint that rolls back undoes its changes before it is released`() async throws {
        let database = SQL.Recording()
        try await database.write { connection throws(ISO.`9075`.`3`.Error) in
            do throws(ISO.`9075`.`3`.Failure<Never>) { try connection.savepoint { .rollback } } catch { throw .execution("\(error)") }
        }
        #expect(
            database.executed.map(\.sql) == [#"SAVEPOINT "sql_scope""#, #"ROLLBACK TO SAVEPOINT "sql_scope""#, #"RELEASE SAVEPOINT "sql_scope""#]
        )
    }

    @Test func `a body that throws is undone and its error thrown on`() async throws {
        let database = SQL.Recording()
        let thrown = try await database.write { connection throws(ISO.`9075`.`3`.Error) -> Refused? in
            do throws(ISO.`9075`.`3`.Failure<Refused>) {
                try connection.savepoint { () throws(Refused) -> SQL.Completion in throw Refused() }
                return nil
            } catch {
                guard case .body(let refused) = error else { throw .execution("\(error)") }
                return refused
            }
        }
        #expect(thrown == Refused())
        #expect(
            database.executed.map(\.sql) == [#"SAVEPOINT "sql_scope""#, #"ROLLBACK TO SAVEPOINT "sql_scope""#, #"RELEASE SAVEPOINT "sql_scope""#]
        )
    }
}
