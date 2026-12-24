public import SQL
import SQL_Macros

extension Laws {
    struct Refusal: SQL.Failure, Equatable {
        var statement: ISO.`9075`.`3`.Error?

        init(statement: ISO.`9075`.`3`.Error?) {
            self.statement = statement
        }

        init(_ error: ISO.`9075`.`3`.Error) {
            self.statement = error
        }
    }
}
