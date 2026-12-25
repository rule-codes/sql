import SQL

extension Laws {
    static func orders(
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        _ collector: Collector
    ) throws(ISO.`9075`.`3`.Error) {
        typealias Entry = Turned.Entry
        collector.expect(
            "an ascending order shows the null rows last",
            try Entry.order { ($0.seen.asc(), $0.id.asc()) }.limit(4).select { $0.id }.fetch.all(connection),
            [4, 2, 5, 1]
        )
        collector.expect(
            "a descending order shows the null rows first",
            try Entry.order { ($0.seen.desc(), $0.id.desc()) }.limit(4).select { $0.id }.fetch.all(connection),
            [3, 1, 5, 2]
        )
        collector.expect(
            "an order by a bare column shows the null rows last",
            try Entry.order { ($0.seen, $0.id) }.limit(4).select { $0.id }.fetch.all(connection),
            [4, 2, 5, 1]
        )
        collector.expect(
            "an order by a key path shows the null rows last",
            try Entry.order(by: \.seen).order(by: \.id).limit(4).select { $0.id }.fetch.all(connection),
            [4, 2, 5, 1]
        )
        collector.expect(
            "an ascending order shows the null rows first where it says so",
            try Entry.order { ($0.seen.asc(nulls: .first), $0.id.asc()) }.limit(4).select { $0.id }.fetch.all(connection),
            [1, 3, 4, 2]
        )
        collector.expect(
            "a descending order shows the null rows last where it says so",
            try Entry.order { ($0.seen.desc(nulls: .last), $0.id.desc()) }.limit(4).select { $0.id }.fetch.all(connection),
            [5, 2, 4, 3]
        )
        collector.expect(
            "a window ordered by a bare column numbers the null rows last",
            try Entry.order(by: \.id).select { entry in
                SQL.Window.rowNumber().over { $0.order(by: entry.seen).order(by: entry.id) }
            }
            .fetch.all(connection),
            [4, 2, 5, 1, 3]
        )
        collector.expect(
            "a text aggregate ordered by a bare column adds the null rows last",
            try Entry.select { $0.list.concatenated(separator: ",", order: $0.seen) }.fetch.all(connection),
            ["a,b,b,a,a"]
        )
    }
}
