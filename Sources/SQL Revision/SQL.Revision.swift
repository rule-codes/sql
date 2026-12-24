public import Cardinal
public import ISO_9075_3
public import SQL

extension SQL {
    public struct Revision: Sendable, Hashable {
        public let table: ISO.`9075`.`2`.Identifier

        public init(table: ISO.`9075`.`2`.Identifier = Self.defaultTable) {
            self.table = table
        }
    }
}

extension SQL.Revision {
    public static var defaultTable: ISO.`9075`.`2`.Identifier { ISO.`9075`.`2`.Identifier("_sql_revision") }

    public func create(in connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
        _ = try connection.execute("CREATE TABLE \(table) (\(quote: "number") BIGINT NOT NULL)")
        _ = try connection.execute("INSERT INTO \(table) (\(quote: "number")) VALUES (0)")
    }

    public func number(in connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) -> Cardinal {
        let numbers = try connection.fetchAll("SELECT \(quote: "number") FROM \(table)") { row throws(ISO.`9075`.`3`.Error) -> Cardinal in
            guard case .int(let number) = try row.value(at: 0) else {
                throw .decoding("a revision number, not \(try row.value(at: 0))")
            }
            do throws(Cardinal.Error) {
                return try Cardinal(Int(number))
            } catch {
                throw .decoding("a revision number of \(number) is no cardinal: \(error)")
            }
        }
        guard numbers.count == 1, let number = numbers.first else { throw .decoding("one revision row, not \(numbers.count)") }
        return number
    }

    public func hold(in connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
        _ = try connection.execute("UPDATE \(table) SET \(quote: "number") = \(quote: "number")")
    }

    public func move(in connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
        _ = try connection.execute("UPDATE \(table) SET \(quote: "number") = \(quote: "number") + 1")
    }
}
