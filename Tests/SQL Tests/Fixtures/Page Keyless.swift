import ISO_9075_Call_Level_Interface
import SQL

private func proof(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) {
    _ = try Mark.all.fetch.page(connection, by: { $0.list.asc() }, after: nil, limit: 2)
}
