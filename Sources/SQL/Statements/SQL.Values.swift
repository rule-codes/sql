// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_2

extension SQL {
    public struct Values<QueryValue>: SQL.Query.Partial, _SelectSource {
        private let rows: [[ISO.`9075`.`2`.Fragment]]
        package let _valuesElements: [SQL.Layout]

        public init(@SQL.Rows<QueryValue>.Builder _ values: () -> SQL.Rows<QueryValue>) {
            let built = values()
            rows = built.rows
            _valuesElements = built.elements
        }
    }
}

extension SQL.Values {
    public typealias From = Never

    public var query: ISO.`9075`.`2`.Fragment {
        guard !rows.isEmpty else { return "" }
        var query: ISO.`9075`.`2`.Fragment = "VALUES "
        query.append(
            rows
                .map { "(\($0.joined(separator: ", ")))" as ISO.`9075`.`2`.Fragment }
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
        self.init(values: values, alias: Columns.primary.name)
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
            from: alias.map { "\(values.fragment) AS \(quote: $0)" } ?? values.fragment,
            isEmpty: values.query.isEmpty
        )
    }

    public func `where`<Predicate: _OptionalPromotable<Bool?>>(
        _ keyPath: KeyPath<Columns, Predicate>
    ) -> Self
    where From == SQL.Values<Columns>, Predicate: SQL.Query.Representable & SQL.Query.Bindable {
        _where(_valuesNamedColumns()[dynamicMember: keyPath].fragment)
    }

    public func `where`(
        @SQL.Query.Builder<Bool>
        _ predicate: (SQL.Columns.Values<Columns>) -> [ISO.`9075`.`2`.Fragment]
    ) -> Self
    where From == SQL.Values<Columns> {
        var select = self
        for fragment in predicate(_valuesNamedColumns()) {
            select = select._where(fragment)
        }
        return select
    }

    public func `where`<each C: SQL.Query.Expression>(
        @SQL.Query.Builder<Bool>
        _ predicate: (repeat SQL.Columns.Values<each C>) -> [ISO.`9075`.`2`.Fragment]
    ) -> Self
    where From == SQL.Values<(repeat each C)> {
        var select = self
        let columns: (repeat SQL.Columns.Values<each C>) = _valuesColumnNames()
        for fragment in predicate(repeat each columns) {
            select = select._where(fragment)
        }
        return select
    }

    public func order<Member: SQL.Query.Representable & SQL.Query.Bindable>(
        by ordering: KeyPath<Columns, Member>
    ) -> Self
    where From == SQL.Values<Columns> {
        var select = self
        for fragment in _valuesNamedColumns()[dynamicMember: ordering].orderings {
            select = select._order(fragment)
        }
        return select
    }

    public func order(
        @SQL.Query.Builder<_OrderClause>
        by ordering: (SQL.Columns.Values<Columns>) -> [ISO.`9075`.`2`.Fragment]
    ) -> Self
    where From == SQL.Values<Columns> {
        var select = self
        for fragment in ordering(_valuesNamedColumns()) {
            select = select._order(fragment)
        }
        return select
    }

    public func order<each C: SQL.Query.Expression>(
        @SQL.Query.Builder<_OrderClause>
        by ordering: (repeat SQL.Columns.Values<each C>) -> [ISO.`9075`.`2`.Fragment]
    ) -> Self
    where From == SQL.Values<(repeat each C)> {
        var select = self
        let columns: (repeat SQL.Columns.Values<each C>) = _valuesColumnNames()
        for fragment in ordering(repeat each columns) {
            select = select._order(fragment)
        }
        return select
    }

    private func _valuesColumnNames<each C: SQL.Query.Expression>()
        -> (repeat SQL.Columns.Values<each C>)
    where From == SQL.Values<(repeat each C)> {
        let names = _valuesElements.flatMap { $0.columns.map(\.name) }
        return _valuesColumns { range in
            range.map { position in
                let name = names.indices.contains(position) ? names[position] : nil
                return "\(quote: name ?? "column\(position + 1)")"
            }
        }
    }

    private func _valuesNamedColumns() -> SQL.Columns.Values<Columns>
    where From == SQL.Values<Columns> {
        let names = _valuesElements.flatMap { $0.columns.map(\.name) }
        return SQL.Columns.Values(
            columns: names.indices.map { "\(quote: names[$0] ?? "column\($0 + 1)")" },
            elements: _valuesElements
        )
    }
}

extension SQL.Values: Swift.Sendable where QueryValue: Swift.Sendable {}
