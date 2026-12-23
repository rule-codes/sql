import ISO_9075_Call_Level_Interface
import SQL

private func proof(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) {
    _ = try Task.all.fetch.page(connection, by: { $0.due.asc() }, after: (5, 2), limit: 2)
    _ = try Task.all.fetch.page(connection, after: 2, limit: 2)
    _ = try Mark.all.fetch.page(connection, unique: { ($0.list.asc(), $0.entry.asc()) }, after: nil, limit: 2)
    _ = try Task.select { $0.due }.distinct().fetch.page(connection, unique: { $0.due.asc() }, after: nil, limit: 2)
    _ = try Task.group(by: \.due).select { $0.due }.fetch.page(connection, unique: { $0.due.asc() }, after: nil, limit: 2)
    _ = try Task.join(Mark.all) { $0.id.eq($1.entry) }.select { $1.list }.fetch.page(connection, unique: { ($0.id.asc(), $1.list.asc()) }, after: nil, limit: 2)
}
