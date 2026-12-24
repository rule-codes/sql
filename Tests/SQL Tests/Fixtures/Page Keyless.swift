import ISO_9075_3
import SQL

private func proof(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
    _ = try Mark.all.fetch.page(connection, by: { $0.list.asc() }, after: nil, limit: 2)
}
