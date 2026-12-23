import SQL
import SQL_Macros

@Table("tasks")
struct Task {
    let id: Int
    var due: Int
}

@Table("marks")
struct Mark {
    let list: String
    let entry: Int
}
