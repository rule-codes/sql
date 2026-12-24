import ISO_9075_3
import SQL

private func proof(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
    _ = try Task.group(by: \.due).select { $0.due }.fetch.page(connection, by: { $0.due.asc() }, after: nil, limit: 2)
}
