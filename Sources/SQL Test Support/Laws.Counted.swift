import ISO_9075_Call_Level_Interface
import SQL
import SQL_Revision

extension Laws {
    struct Counted: SQL.Transaction {}
}

extension Laws.Counted {
    func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> Int {
        try Laws.count(Laws.counter, in: connection)
    }
}
