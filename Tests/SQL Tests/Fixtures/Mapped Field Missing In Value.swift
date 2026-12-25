import SQL
import SQL_Macros

@Table("long")
@Mapped(Memo.self)
struct Long {
    let name: String
    let since: Int
    let extra: String
}
