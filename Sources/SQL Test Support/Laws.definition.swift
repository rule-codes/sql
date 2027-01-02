public import SQL

extension Laws {
    public static func definition<Definition: SQL.Definition>(_ definition: Definition) -> [Violation] {
        let collector = Collector()
        let names = Definition.all.map(\.name)
        collector.expect("a definition names each column once", Set(names).count, names.count)
        collector.expect("a definition writes the columns that are writable, in their order", Definition.writable.map(\.name), Definition.all.filter(\.isWritable).map(\.name))
        collector.expect("a definition is written as its columns, in their order", definition._allFragments.map(text), Definition.all.map { text($0.fragment) })
        return collector.violations
    }

    public static func selection<Selection: SQL.Selection>(_ selection: Selection) -> [Violation] {
        let collector = Collector()
        collector.expect("a selection has an expression for each column of its table", selection.all.count, Selection.QueryValue.Definition.all.count)
        return collector.violations
    }

    public static func key<Definition: SQL.Keyed.Definition>(of definition: Definition) -> [Violation] {
        let collector = Collector()
        let names = definition.primaryKey._names
        collector.expect("a primary key has a column", names.isEmpty, false)
        collector.expect("a primary key names each of its columns once", Set(names).count, names.count)
        collector.expect("a primary key is made of columns of its table", Set(names).subtracting(Definition.all.map(\.name)), [])
        return collector.violations
    }

    public static func column<Column: SQL.Columns.Expression>(_ column: Column, of row: Column.Root) -> [Violation] {
        let collector = Collector()
        let stated = Column.Root.Definition.all.first { $0.name == column.name }
        collector.expect("a column has one name, its own", column._names, [column.name])
        collector.expect("a column is written as its table states it", stated.map { text($0.fragment) }, text(column.fragment))
        collector.expect(
            "a column reads from a row the value its table writes there",
            stated.map { text($0.render(row)) },
            text(Column.Value(output: row[keyPath: column.keyPath]).fragment)
        )
        return collector.violations
    }

    public static func writing<Column: SQL.Columns.Writable>(to column: Column) -> [Violation] {
        let collector = Collector()
        collector.expect("a column that is writable is one its table writes", Column.Root.Definition.writable.contains { $0.name == column.name }, true)
        return collector.violations
    }
}
