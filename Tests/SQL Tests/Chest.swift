import ISO_9075_2
import SQL
import SQL_Macros

@Table("chests")
struct Chest: Equatable, Sendable {
    let id: Int
    var name: String
    var note: String?
    @Column(generated: .stored) let size: Int
}

@Table("slots")
struct Slot: Equatable, Sendable {
    @Selection
    struct Key: Equatable, Sendable {
        let shelf: String
        let place: Int
    }

    let id: Key
    var chest: Int?
}

extension Chest {
    static let one = Chest(id: 1, name: "one", note: nil, size: 3)
    static let two = Chest(id: 2, name: "two", note: "heavy", size: 4)
}
