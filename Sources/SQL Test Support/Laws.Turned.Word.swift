import SQL
import SQL_Macros

extension Laws.Turned {
    @Table("sql_page_laws_words")
    struct Word: Equatable, Sendable {
        @Column(primaryKey: true) let name: String
        var due: Int
    }
}
