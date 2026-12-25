import SQL
import SQL_Macros

struct Memo {
    let name: String
    let since: Int

    init(name: String, since: Int? = nil) {
        self.name = name
        self.since = since ?? 0
    }
}
