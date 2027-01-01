import Cardinal
import ISO_9075_2
import ISO_9075_3
import SQL
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Savepoint Tests` {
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

extension `Savepoint Tests` {
    final class Log {
        var statements: [String] = []
    }

    struct Refusing: ISO.`9075`.`3`.Connection {
        let dialect = `Fetching Tests`.Numbered()
        let refused: Set<Int>
        let log = Log()

        func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal {
            log.statements.append(statement.sql)
            if refused.contains(log.statements.count) { throw .execution("statement \(log.statements.count)") }
            return 0
        }

        func fetchAll<Value>(
            _ statement: ISO.`9075`.`2`.Rendering,
            decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
        ) throws(ISO.`9075`.`3`.Error) -> [Value] { [] }
    }

    static func thrown(_ connection: Refusing, _ body: () throws(Refused) -> SQL.Completion) -> ISO.`9075`.`3`.Failure<Refused>? {
        do throws(ISO.`9075`.`3`.Failure<Refused>) {
            try connection.savepoint(body)
            return nil
        } catch {
            return error
        }
    }

    @Test func `a savepoint that cannot start runs nothing`() {
        let connection = Refusing(refused: [1])
        var ran = false
        let error = Self.thrown(connection) { () throws(Refused) in
            ran = true
            return .commit
        }
        guard case .database(.execution("statement 1")) = error else {
            Issue.record("thrown: \(String(describing: error))")
            return
        }
        #expect(!ran)
        #expect(connection.log.statements == [#"SAVEPOINT "sql_scope""#])
    }

    @Test func `a savepoint that cannot be released is undone, and the first error is thrown on`() {
        let connection = Refusing(refused: [2, 3])
        let error = Self.thrown(connection) { () throws(Refused) in .commit }
        guard case .database(.execution("statement 2")) = error else {
            Issue.record("thrown: \(String(describing: error))")
            return
        }
        #expect(connection.log.statements == [#"SAVEPOINT "sql_scope""#, #"RELEASE SAVEPOINT "sql_scope""#, #"ROLLBACK TO SAVEPOINT "sql_scope""#])
    }
}
