import SQL
import SQL_Macros

extension Laws {
    @Table("sql_search_laws")
    struct Searched: Equatable, Sendable {
        let id: Int
        var body: String
    }
}
