import SQL
import SQL_Macros

extension Laws.Turned {
    @Table("sql_page_laws_marks")
    struct Mark: Equatable, Sendable {
        let list: String
        let entry: Int
    }
}
