public import SQL

extension Laws {
    public static func following(_ database: some SQL.Follow.Database) async throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let collector = Collector()
        _ = try await database.execute(#"CREATE TABLE "sql_follow_laws" ("id" INTEGER PRIMARY KEY)"#)
        await collector.attempt("a followed read runs to the end") { () async throws(ISO.`9075`.`3`.Error) in try await follow(database, collector) }
        _ = try await database.execute(#"DROP TABLE "sql_follow_laws""#)
        return collector.violations
    }

    static func follow<Database: SQL.Follow.Database>(_ database: Database, _ collector: Collector) async throws(ISO.`9075`.`3`.Error) {
        var answers = database.following { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) -> Int in
            try SQL.Expression(#"SELECT COUNT(*) FROM "sql_follow_laws""#, as: Int.self).fetch.one(connection) ?? -1
        }
        .makeAsyncIterator()
        collector.expect("a followed read first gives the answer as it stands", try await next(of: &answers), 0)
        _ = try await database.execute(#"INSERT INTO "sql_follow_laws" ("id") VALUES (1)"#)
        collector.expect("a followed read gives the answer that a write changed", try await next(of: &answers), 1)
        _ = try await database.execute(#"UPDATE "sql_follow_laws" SET "id" = 3 WHERE "id" = 1"#)
        _ = try await database.execute(#"INSERT INTO "sql_follow_laws" ("id") VALUES (2)"#)
        collector.expect("a followed read gives no answer twice where a write changed nothing of it", try await next(of: &answers), 2)
    }

    private static func next(of answers: inout AsyncThrowingStream<Int, any Swift::Error>.Iterator) async throws(ISO.`9075`.`3`.Error) -> Int? {
        do throws(any Swift::Error) {
            return try await answers.next(isolation: #isolation)
        } catch {
            throw (error as? ISO.`9075`.`3`.Error) ?? .execution("\(error)")
        }
    }
}
