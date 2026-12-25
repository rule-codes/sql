import SQL
import SQL_Macros

@Table("stated")
@Mapped(Memo.self)
struct Stated {
    let name: String
    let since: Int
}
