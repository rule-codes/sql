import ISO_9075_Call_Level_Interface
import SQL

private func proof(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) {
    _ = try Task.join(Mark.all) { $0.id.eq($1.entry) }.select { $1.list }.fetch.page(connection, by: { $0.due.asc() }, after: nil, limit: 2)
}
