import ISO_9075_Call_Level_Interface
public import SQL
import SQL_Macros

extension Laws {
    struct Inserting: SQL.Transaction {
        let failing: Bool
    }
}

extension Laws.Inserting {
    func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(Laws.Refusal) {
        try Laws.Refusal.database { () throws(ISO.`9075`.Error) in
            _ = try connection.execute(#"INSERT INTO "sql_execution_laws_rollbacks" ("id") VALUES (1)"#)
            if failing { _ = try connection.execute(#"SELECT "missing" FROM "sql_execution_laws_rollbacks""#) }
        }
        throw Laws.Refusal(statement: nil)
    }
}
