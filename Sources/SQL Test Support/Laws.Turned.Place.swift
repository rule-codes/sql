import SQL
import SQL_Macros

extension Laws.Turned {
    @Table("sql_page_laws_places")
    struct Place: Equatable, Sendable {
        let id: Key
        var due: Int
    }
}
