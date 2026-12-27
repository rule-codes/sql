import SQL
import SQL_Macros

extension Laws {
    struct Taking: SQL.Transaction {
        let account: Int
    }
}

extension Laws.Taking {
    func run(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
        let account = Laws.Account.where { $0.id.eq(self.account) }
        guard let taken = try account.select({ $0.taken }).held().fetch.one(connection) else {
            throw .decoding("the account \(self.account), not no row")
        }
        try account.update { $0.taken = taken.add.saturating(.one) }.execute(connection)
    }
}
