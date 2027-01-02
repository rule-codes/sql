public import SQL

extension Laws {
    public static func statement<Statement: SQL.Statement>(
        _ statement: Statement,
        maximum bound: Cardinal,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let collector = Collector()
        let every = try rows(statement.query, on: connection)
        let bounded = try rows(statement.query(maximum: bound), on: connection)
        let told = Int(clamping: bound.add.saturating(.one))
        collector.expect("a statement within a bound gives its rows in the same order", bounded, Array(every.prefix(bounded.count)))
        collector.expect("a statement within a bound gives all its rows, or more than the bound", bounded.count >= min(every.count, told), true)
        return collector.violations
    }

    public static func select<Statement: SQL.Query.Select>(_ statement: Statement) -> [Violation] {
        let collector = Collector()
        collector.expect("a select is the select it gives", text(statement.select().query), text(statement.query))
        return collector.violations
    }

    public static func part<Part: SQL.Query.Partial>(
        _ part: Part,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [Violation] {
        let collector = Collector()
        let alone = try rows(part.query, on: connection)
        let joined = try rows(part.union(.all, part).query, on: connection)
        collector.expect("a part of a statement gives its rows each time it stands in one", joined.sorted(), (alone + alone).sorted())
        return collector.violations
    }

    public static func loading<Loading: SQL.Loading>(
        _ loading: Loading,
        from query: SQL.SelectOf<Loading.Record>,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [Violation] where Loading.Value: Equatable {
        let collector = Collector()
        let records = try query.fetch.all(connection)
        let values = try loading.values(of: records, from: query, connection)
        collector.expect("a loading gives one value for each row", values.count, records.count)
        collector.expect("a loading gives each value at the place of its row", try loading.values(of: records.reversed(), from: query, connection), values.reversed())
        collector.expect("a loading of no row gives no value", try loading.values(of: [], from: query, connection), [])
        return collector.violations
    }

    static func rows(
        _ fragment: ISO.`9075`.`2`.Fragment,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [String] {
        try connection.fetchAll(fragment) { row throws(ISO.`9075`.`3`.Error) in try SQL.Row(row).values.map(Lock.text(of:)).joined(separator: ", ") }
    }
}
