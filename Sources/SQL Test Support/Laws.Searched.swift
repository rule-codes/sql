import ISO_9075_Call_Level_Interface
import SQL
import SQL_Macros

extension Laws {
    @Table("sql_search_laws")
    struct Searched: Equatable, Sendable {
        let id: Int
        var body: String
    }
}
