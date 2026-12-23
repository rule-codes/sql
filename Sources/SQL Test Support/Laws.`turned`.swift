import SQL

extension Laws {
    static let turned: [ISO.`9075`.Fragment] = [
        #"CREATE TABLE "sql_page_laws_entries" ("id" INTEGER PRIMARY KEY, "due" INTEGER NOT NULL, "seen" INTEGER, "list" TEXT NOT NULL)"#,
        #"CREATE TABLE "sql_page_laws_words" ("name" TEXT NOT NULL PRIMARY KEY, "due" INTEGER NOT NULL)"#,
        #"CREATE TABLE "sql_page_laws_places" ("shelf" TEXT NOT NULL, "slot" INTEGER NOT NULL, "due" INTEGER NOT NULL, PRIMARY KEY ("shelf", "slot"))"#,
        #"CREATE TABLE "sql_page_laws_marks" ("list" TEXT NOT NULL, "entry" INTEGER NOT NULL)"#,
    ]

    static func pages(on connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> [Violation] {
        typealias Entry = Turned.Entry
        typealias Word = Turned.Word
        typealias Place = Turned.Place
        typealias Mark = Turned.Mark
        for statement in turned { _ = try connection.execute(statement) }
        let collector = Collector()

        let entries = [
            Entry(id: 1, due: 5, seen: nil, list: "a"),
            Entry(id: 2, due: 5, seen: 9, list: "b"),
            Entry(id: 3, due: 5, seen: nil, list: "a"),
            Entry(id: 4, due: 6, seen: 8, list: "a"),
            Entry(id: 5, due: 4, seen: 9, list: "b"),
        ]
        let places = [("a", 1), ("a", 2), ("b", 1), ("b", 2), ("c", 1)].map { Place(id: Place.Key(shelf: $0.0, slot: $0.1), due: 3) }
        let marks = [("a", 1), ("b", 2), ("c", 3), ("a", 4), ("b", 5)].map { Mark(list: $0.0, entry: $0.1) }
        try Entry.insert { entries }.execute(connection)
        try Word.insert { ["d", "b", "a", "c", "e"].map { Word(name: $0, due: $0 == "e" ? 1 : 2) } }.execute(connection)
        try Place.insert { places.reversed() }.execute(connection)
        try Mark.insert { marks.reversed() }.execute(connection)

        for limit in [1, 2, 3, 5] as [Cardinal] {
            func turn<Row, Start>(
                _ law: String,
                _ expected: [Row],
                _ page: (Start?) throws(ISO.`9075`.Error) -> SQL.Paged<Row, Start>
            ) throws(ISO.`9075`.Error) where Row: Equatable {
                var rows: [Row] = []
                var start: Start?
                var pages = 0
                repeat {
                    let page = try page(start)
                    rows += page.rows
                    start = page.next
                    pages += 1
                } while start != nil && pages <= expected.count
                collector.expect("\(law), \(limit) at a time", rows, expected)
            }

            try turn("pages of rows equal in the ordered column share no row and skip none", [5, 1, 2, 3, 4]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, by: { $0.due.asc() }, after: start, limit: limit)
            }
            try turn("a descending order turns its pages the other way round, key included", [4, 3, 2, 1, 5]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, by: { $0.due.desc() }, after: start, limit: limit)
            }
            try turn("pages order by several columns, each in its own direction", [5, 2, 1, 3, 4]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, by: { ($0.list.desc(), $0.due.asc()) }, after: start, limit: limit)
            }
            try turn("pages in ascending order show the null rows last", [4, 2, 5, 1, 3]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, by: { $0.seen.asc() }, after: start, limit: limit)
            }
            try turn("pages in descending order show the null rows first", [3, 1, 5, 2, 4]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, by: { $0.seen.desc() }, after: start, limit: limit)
            }
            try turn("pages show the null rows first where the order says so", [1, 3, 4, 2, 5]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, by: { $0.seen.asc(nulls: .first) }, after: start, limit: limit)
            }
            try turn("pages show the null rows last where the order says so", [5, 2, 4, 3, 1]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, by: { $0.seen.desc(nulls: .last) }, after: start, limit: limit)
            }
            try turn("a filter holds on every page", [1, 3, 4]) { start throws(ISO.`9075`.Error) in
                try Entry.where { $0.list.eq("a") }.fetch.page(connection, select: { $0.id }, by: { $0.due.asc() }, after: start, limit: limit)
            }
            try turn("pages order by the key alone", entries) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, after: start, limit: limit)
            }
            try turn("pages order by the key alone, newest first", [5, 4, 3, 2, 1]) { start throws(ISO.`9075`.Error) in
                try Entry.all.fetch.page(connection, select: { $0.id }, before: start, limit: limit)
            }
            try turn("a text key makes an order unique", ["e", "a", "b", "c", "d"]) { start throws(ISO.`9075`.Error) in
                try Word.all.fetch.page(connection, select: { $0.name }, by: { $0.due.asc() }, after: start, limit: limit)
            }
            try turn("a key of several columns makes an order unique", places) { start throws(ISO.`9075`.Error) in
                try Place.all.fetch.page(connection, by: { $0.due.asc() }, after: start, limit: limit)
            }
            try turn("a key of several columns descends in each of them", Array(places.reversed())) { start throws(ISO.`9075`.Error) in
                try Place.all.fetch.page(connection, before: start, limit: limit)
            }
            try turn("a table without a key turns in the unique order its caller states", marks) { start throws(ISO.`9075`.Error) in
                try Mark.all.fetch.page(connection, unique: { $0.entry.asc() }, after: start, limit: limit)
            }
            try turn("distinct values turn in the unique order their caller states", ["a", "b", "c"]) { start throws(ISO.`9075`.Error) in
                try Mark.select { $0.list }.distinct().fetch.page(connection, unique: { $0.list.asc() }, after: start, limit: limit)
            }
            try turn("groups turn in an order by their aggregate and their column", ["a", "b", "c"]) { start throws(ISO.`9075`.Error) in
                try Mark.group(by: \.list).select { $0.list }.fetch.page(connection, unique: { ($0.entry.count().desc(), $0.list.asc()) }, after: start, limit: limit)
            }
            try turn("the rows of a join turn in the unique order their caller states", ["b", "a", "b", "c", "a"]) { start throws(ISO.`9075`.Error) in
                try Entry.join(Mark.all) { $0.id.eq($1.entry) }.select { $1.list }.fetch.page(connection, unique: { ($0.due.asc(), $1.entry.asc()) }, after: start, limit: limit)
            }
        }
        return collector.violations
    }
}
