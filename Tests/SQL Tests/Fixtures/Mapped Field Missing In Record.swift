import SQL
import SQL_Macros

@Table("short")
@Mapped(Memo.self)
struct Short {
    let name: String
}
