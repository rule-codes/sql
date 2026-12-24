import SQL
import SQL_Macros

extension Laws {
    @Table("sql_hold_laws_accounts")
    struct Account: Equatable, Sendable {
        let id: Int
        var taken: Cardinal
    }
}

extension Laws.Account {
    static let table: ISO.`9075`.`2`.Identifier = ISO.`9075`.`2`.Identifier("sql_hold_laws_accounts")
}
