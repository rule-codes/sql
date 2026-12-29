import SQL
import SQL_Revision

extension Laws {
    struct Increment: SQL.Transaction {}
}

extension Laws.Increment {
    func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
        let value = try Laws.count(Laws.counter, in: connection)
        let next = value.addingReportingOverflow(1)
        guard !next.overflow else { throw .decoding("a count that can go up by one, not \(value)") }
        _ = try connection.execute("UPDATE \(Laws.counter) SET \(quote: "value") = \(ISO.`9075`.`2`.Value.int(Int64(next.partialValue)))")
    }
}
