public import SQL

extension Laws {
    public static func table<Table: SQL.Table & Equatable>(of row: Table) -> [Violation] {
        let collector = Collector()
        collector.expect("a table has a name", Table.primary.name.isEmpty, false)
        collector.expect("a table is as wide as its columns", Table._columnWidth, Cardinal(UInt(Table.Definition.all.count)))
        read(row, from: stored(row), collector)
        return collector.violations
    }

    public static func key<Table: SQL.Keyed.Table>(of row: Table) -> [Violation] {
        let collector = Collector()
        let names = Table.columns.primaryKey._names
        collector.expect(
            "the primary key of a row is what the row writes in the columns of its key",
            Table.PrimaryKey(output: row.primaryKey)._allFragments.map(text),
            names.compactMap { name in Table.Definition.all.first { $0.name == name } }.map { text($0.render(row)) }
        )
        return collector.violations
    }

    public static func draft<Draft: SQL.Draft>(_: Draft.Type, of source: Draft.SourceTable) -> [Violation] {
        let collector = Collector()
        let draft = Draft(source)
        collector.expect("a draft is a row of the table of its source", Draft.primary.name, Draft.SourceTable.primary.name)
        for column in Draft.Definition.all {
            let stated = Draft.SourceTable.Definition.all.first { $0.name == column.name }
            collector.expect("a draft of a row holds in \(column.name) what the row holds", text(column.render(draft)), stated.map { text($0.render(source)) } ?? "no column")
        }
        return collector.violations
    }

    public static func mapping<Record: SQL.Mapped>(_ value: Record.Value, through _: Record.Type) -> [Violation] where Record.Value: Equatable {
        let collector = Collector()
        do throws(SQL.Unreadable) {
            collector.expect("a value comes back from its row", try Record(value).value(), value)
        } catch {
            collector.record("a row made from a value is readable", expected: "\(value)", actual: "\(error)")
        }
        return collector.violations
    }

    public static func aliases<One: SQL.Alias, Other: SQL.Alias>(_: One.Type, _: Other.Type) -> [Violation] {
        let collector = Collector()
        collector.expect("an alias has a name", One.name.isEmpty || Other.name.isEmpty, false)
        collector.expect("two aliases of one statement have names of their own", One.name == Other.name, false)
        return collector.violations
    }

    static func stored<Table: SQL.Table>(_ row: Table) -> [ISO.`9075`.`2`.Value] {
        Table.Definition.all.map { column in column.isNull(row) ? .null : bound(in: column.render(row)).first ?? .null }
    }

    static func bound(in fragment: ISO.`9075`.`2`.Fragment) -> [ISO.`9075`.`2`.Value] {
        fragment.segments.compactMap { segment in if case .value(let value) = segment { value } else { nil } }
    }
}
