import SQL
import SQL_Macros

extension Laws.Turned.Place {
    @Selection
    struct Key: Equatable, Sendable {
        let shelf: String
        let slot: Int
    }
}
