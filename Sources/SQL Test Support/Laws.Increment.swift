import ISO_9075_Call_Level_Interface
import SQL
import SQL_Revision

extension Laws {
    struct Increment: SQL.Transaction {}
}

extension Laws.Increment {
    func run(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) {
        let value = try Laws.count(Laws.counter, in: connection)
        _ = try connection.execute("UPDATE \(Laws.counter) SET \(quote: "value") = \(ISO.`9075`.Value.int(Int64(value + 1)))")
    }
}
