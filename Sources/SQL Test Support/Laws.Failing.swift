import SQL
import SQL_Revision

extension Laws {
    struct Failing: SQL.Transaction {}
}

extension Laws.Failing {
    func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(Laws.Refusal) {
        throw Laws.Refusal(statement: nil)
    }
}
