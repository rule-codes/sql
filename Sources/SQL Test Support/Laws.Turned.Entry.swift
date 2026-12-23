import SQL
import SQL_Macros

extension Laws.Turned {
    @Table("sql_page_laws_entries")
    struct Entry: Equatable, Sendable {
        let id: Int
        var due: Int
        var seen: Int?
        var list: String
    }
}
