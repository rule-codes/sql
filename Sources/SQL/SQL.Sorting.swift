import ISO_9075
public import Order

extension SQL {
    public struct Sorting<Record: SQL.Keyed.Table, each Key: SQL.Query.Bindable & Comparable>
    where
        Record.QueryOutput == Record,
        Record.PrimaryKey: SQL.Query.Bindable,
        Record.PrimaryKey.QueryOutput == Record.PrimaryKey,
        repeat (each Key).QueryOutput == each Key
    {
        let direction: Order.Direction
        let columns: (repeat SQL.Columns.Stored<Record, each Key>)

        public init(
            _ direction: Order.Direction = .ascending,
            by columns: (Record.Definition) -> (repeat SQL.Columns.Stored<Record, each Key>)
        ) {
            self.direction = direction
            self.columns = columns(Record.columns)
        }
    }
}

extension SQL.Sorting {
    public func cursor(at record: Record) -> Cursor {
        Cursor(repeat record[keyPath: (each columns).keyPath], primary: record[keyPath: Record.columns.primaryKey.keyPath])
    }
}

extension SQL.Sorting {
    private var names: [ISO.`9075`.Fragment] {
        var names: [ISO.`9075`.Fragment] = []
        for column in repeat each columns { names.append(column.fragment) }
        names.append(Record.columns.primaryKey.fragment)
        return names
    }

    var orderings: [ISO.`9075`.Fragment] {
        switch direction {
        case .ascending: names.map { "\($0) ASC" }
        case .descending: names.map { "\($0) DESC" }
        }
    }

    func rows(after cursor: Cursor) -> SQL.Where<Record> {
        var values: [ISO.`9075`.Fragment] = []
        for key in repeat each cursor.keys { values.append("\(key.parameter)") }
        values.append("\(cursor.primary.parameter)")
        let (left, right) = (names.joined(separator: ", "), values.joined(separator: ", "))
        return switch direction {
        case .ascending: Record.where { _ in SQL.Expression<Bool>("(\(left)) > (\(right))") }
        case .descending: Record.where { _ in SQL.Expression<Bool>("(\(left)) < (\(right))") }
        }
    }
}

extension SQL.Where where From: SQL.Keyed.Table {
    public func sorted<each Key>(
        by sorting: SQL.Sorting<From, repeat each Key>,
        after cursor: SQL.Sorting<From, repeat each Key>.Cursor? = nil
    ) -> SQL.SelectOf<From> {
        let rows = cursor.map { self + sorting.rows(after: $0) } ?? self
        var select = rows.select()
        select.clauses.order += sorting.orderings
        return select
    }
}
