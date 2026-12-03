// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_Foundation

extension SQL {
    public struct Values<QueryValue>: SQL.PartialSelectStatement, _SelectSource {
        private let rows: [[ISO.`9075`.Fragment]]
        package let _valuesElements: [SQL.ValuesElement]

        public init(@SQL.InsertValuesBuilder<QueryValue> _ values: () -> SQL.ValuesRows<QueryValue>) {
            let built = values()
            rows = built.rows
            _valuesElements = built.elements
        }
    }
}

extension SQL.Values {
    public typealias From = Never

    public var query: ISO.`9075`.Fragment {
        guard !rows.isEmpty else { return "" }
        var query: ISO.`9075`.Fragment = "VALUES "
        query.append(
            rows
                .map { "(\($0.joined(separator: ", ")))" as ISO.`9075`.Fragment }
                .joined(separator: ", ")
        )
        return query
    }
}

extension SQL.Select where Joins == () {
    public init(_ values: SQL.Values<Columns>)
    where From == SQL.Values<Columns> {
        self.init(values: values, alias: nil)
    }

    public init(_ values: SQL.Values<Columns>)
    where From == SQL.Values<Columns>, Columns: SQL.Table {
        self.init(values: values, alias: Columns.tableName)
    }

    private init(values: SQL.Values<Columns>, alias: String?)
    where From == SQL.Values<Columns> {
        let elements = values._valuesElements
        let names = elements.flatMap(\.columns).enumerated().map { position, column in
            let decoded = column.decoding("\(quote: "column\(position + 1)")")
            return column.name.map { "\(decoded) AS \(quote: $0)" } ?? decoded
        }
        self.init(
            valuesColumns: names,
            elements: elements,
            from: alias.map { "\(values.queryFragment) AS \(quote: $0)" } ?? values.queryFragment,
            isEmpty: values.query.isEmpty
        )
    }

    public func `where`<Predicate: _OptionalPromotable<Bool?>>(
        _ keyPath: KeyPath<Columns, Predicate>
    ) -> Self
    where From == SQL.Values<Columns>, Predicate: SQL.QueryRepresentable & SQL.QueryBindable {
        _where(_valuesNamedColumns()[dynamicMember: keyPath].queryFragment)
    }

    public func `where`(
        @SQL.QueryFragmentBuilder<Bool>
        _ predicate: (SQL.ValuesColumns<Columns>) -> [ISO.`9075`.Fragment]
    ) -> Self
    where From == SQL.Values<Columns> {
        var select = self
        for fragment in predicate(_valuesNamedColumns()) {
            select = select._where(fragment)
        }
        return select
    }

    public func `where`<each C: SQL.QueryExpression>(
        @SQL.QueryFragmentBuilder<Bool>
        _ predicate: (repeat SQL.ValuesColumns<each C>) -> [ISO.`9075`.Fragment]
    ) -> Self
    where From == SQL.Values<(repeat each C)> {
        var select = self
        let columns: (repeat SQL.ValuesColumns<each C>) = _valuesColumnNames()
        for fragment in predicate(repeat each columns) {
            select = select._where(fragment)
        }
        return select
    }

    public func order<Member: SQL.QueryRepresentable & SQL.QueryBindable>(
        by ordering: KeyPath<Columns, Member>
    ) -> Self
    where From == SQL.Values<Columns> {
        _order(_valuesNamedColumns()[dynamicMember: ordering].queryFragment)
    }

    public func order(
        @SQL.QueryFragmentBuilder<()>
        by ordering: (SQL.ValuesColumns<Columns>) -> [ISO.`9075`.Fragment]
    ) -> Self
    where From == SQL.Values<Columns> {
        var select = self
        for fragment in ordering(_valuesNamedColumns()) {
            select = select._order(fragment)
        }
        return select
    }

    public func order<each C: SQL.QueryExpression>(
        @SQL.QueryFragmentBuilder<()>
        by ordering: (repeat SQL.ValuesColumns<each C>) -> [ISO.`9075`.Fragment]
    ) -> Self
    where From == SQL.Values<(repeat each C)> {
        var select = self
        let columns: (repeat SQL.ValuesColumns<each C>) = _valuesColumnNames()
        for fragment in ordering(repeat each columns) {
            select = select._order(fragment)
        }
        return select
    }

    private func _valuesColumnNames<each C: SQL.QueryExpression>()
        -> (repeat SQL.ValuesColumns<each C>)
    where From == SQL.Values<(repeat each C)> {
        let names = _valuesElements.flatMap { $0.columns.map(\.name) }
        return _valuesColumns { range in
            range.map { position in
                let name = names.indices.contains(position) ? names[position] : nil
                return "\(quote: name ?? "column\(position + 1)")"
            }
        }
    }

    private func _valuesNamedColumns() -> SQL.ValuesColumns<Columns>
    where From == SQL.Values<Columns> {
        let names = _valuesElements.flatMap { $0.columns.map(\.name) }
        return SQL.ValuesColumns(
            columns: names.indices.map { "\(quote: names[$0] ?? "column\($0 + 1)")" },
            elements: _valuesElements
        )
    }
}
