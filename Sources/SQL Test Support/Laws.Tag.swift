import SQL
import SQL_Macros

extension Laws {
    @Table("sql_execution_laws_tags")
    struct Tag: Equatable, Sendable {
        let id: Int
        var sample: Int
        var label: String
    }
}
