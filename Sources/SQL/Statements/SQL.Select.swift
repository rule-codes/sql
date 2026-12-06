// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075

extension SQL.Table {
    public static func select<ResultColumn: SQL.Query.Expression>(
        _ selection: KeyPath<TableColumns, ResultColumn>
    ) -> SQL.Select<ResultColumn.QueryValue, Self, ()>
    where ResultColumn.QueryValue: SQL.Query.Representable {
        SQL.Where().select(selection)
    }

    public static func select<ResultColumn: SQL.Query.Expression>(
        _ selection: (TableColumns) -> ResultColumn
    ) -> SQL.Select<ResultColumn.QueryValue, Self, ()>
    where ResultColumn.QueryValue: SQL.Query.Representable {
        SQL.Where().select(selection)
    }

    public static func select<
        C1: SQL.Query.Expression,
        C2: SQL.Query.Expression,
        each C3: SQL.Query.Expression
    >(
        _ selection: (TableColumns) -> (C1, C2, repeat each C3)
    ) -> SQL.Select<(C1.QueryValue, C2.QueryValue, repeat (each C3).QueryValue), Self, ()>
    where
        C1.QueryValue: SQL.Query.Representable,
        C2.QueryValue: SQL.Query.Representable,
        repeat (each C3).QueryValue: SQL.Query.Representable
    {
        SQL.Where().select(selection)
    }

    public static func distinct() -> SQL.SelectOf<Self> {
        SQL.Where().distinct()
    }

    public static func join<
        each C: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), Self, (F, repeat each J)> {
        SQL.Where().join(other, on: constraint)
    }

    @_documentation(visibility: private)
    public static func join<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: (
            (TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), Self, F> {
        SQL.Where().join(other, on: constraint)
    }

    public static func join<
        each C: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        left other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            Self,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        SQL.Where().join(left: other, on: constraint)
    }

    @available(*, deprecated, renamed: "join(left:on:)")
    public static func leftJoin<
        each C: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            Self,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        join(left: other, on: constraint)
    }

    @_documentation(visibility: private)
    public static func join<each C: SQL.Query.Representable, F: SQL.Table>(
        left other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: (
            (TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), Self, F._Optionalized> {
        SQL.Where().join(left: other, on: constraint)
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(left:on:)")
    public static func leftJoin<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: (
            (TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), Self, F._Optionalized> {
        join(left: other, on: constraint)
    }

    public static func join<
        each C: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        right other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), Self._Optionalized, (F, repeat each J)> {
        SQL.Where<Self>().join(right: other, on: constraint)
    }

    @available(*, deprecated, renamed: "join(right:on:)")
    public static func rightJoin<
        each C: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), Self._Optionalized, (F, repeat each J)> {
        join(right: other, on: constraint)
    }

    @_documentation(visibility: private)
    public static func join<each C: SQL.Query.Representable, F: SQL.Table>(
        right other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: (
            (TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), Self._Optionalized, F> {
        SQL.Where<Self>().join(right: other, on: constraint)
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(right:on:)")
    public static func rightJoin<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: (
            (TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), Self._Optionalized, F> {
        join(right: other, on: constraint)
    }

    public static func join<
        each C: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        full other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            Self._Optionalized,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        SQL.Where<Self>().join(full: other, on: constraint)
    }

    @available(*, deprecated, renamed: "join(full:on:)")
    public static func fullJoin<
        each C: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            Self._Optionalized,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        join(full: other, on: constraint)
    }

    @_documentation(visibility: private)
    public static func join<each C: SQL.Query.Representable, F: SQL.Table>(
        full other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: (
            (TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), Self._Optionalized, F._Optionalized> {
        SQL.Where<Self>().join(full: other, on: constraint)
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(full:on:)")
    public static func fullJoin<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: (
            (TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), Self._Optionalized, F._Optionalized> {
        join(full: other, on: constraint)
    }

    public static func group<C: SQL.Query.Expression>(
        by grouping: (TableColumns) -> C
    ) -> SQL.SelectOf<Self> {
        SQL.Where().group(by: grouping)
    }

    public static func group<
        C1: SQL.Query.Expression,
        C2: SQL.Query.Expression,
        each C3: SQL.Query.Expression
    >(
        by grouping: (TableColumns) -> (C1, C2, repeat each C3)
    ) -> SQL.SelectOf<Self> {
        SQL.Where().group(by: grouping)
    }

    public static func having(
        _ predicate: (TableColumns) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> SQL.SelectOf<Self> {
        SQL.Where().having(predicate)
    }

    public static func order(
        by ordering: KeyPath<TableColumns, some SQL.Query.Expression>
    ) -> SQL.SelectOf<Self> {
        SQL.Where().order(by: ordering)
    }

    public static func order(
        @SQL.Query.Builder<()>
        by ordering: (TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<Self> {
        SQL.Where().order(by: ordering)
    }

    public static func limit(_ maxLength: (some SQL.Query.Expression<Int>)?) -> SQL.SelectOf<Self> {
        SQL.Where().limit(maxLength)
    }

    public static func limit(
        @SQL.Query.Builder<Int>
        _ maxLength: (TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<Self> {
        SQL.Where().limit(maxLength)
    }

    public static func offset(_ offset: (some SQL.Query.Expression<Int>)?) -> SQL.SelectOf<Self> {
        SQL.Where().offset(offset)
    }

    public static func offset(
        @SQL.Query.Builder<Int>
        _ offset: (TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<Self> {
        SQL.Where().offset(offset)
    }

    public static func count() -> SQL.Select<Int, Self, ()> {
        SQL.Where().count()
    }

    public static func count<Filter: SQL.Query.Expression<Bool>>(
        filter: (TableColumns) -> Filter
    ) -> SQL.Select<Int, Self, ()> {
        SQL.Where().count(filter: filter)
    }
}

extension SQL {
    @dynamicMemberLookup
    public struct Select<Columns, From: _SelectSource, Joins>: Sendable {
        @CopyOnWrite var clauses = _SelectClauses()

        fileprivate init(
            isEmpty: Bool,
            distinct: Bool,
            columns: [ISO.`9075`.Fragment],
            from: ISO.`9075`.Fragment? = nil,
            joins: [_JoinClause],
            where: [ISO.`9075`.Fragment],
            group: [ISO.`9075`.Fragment],
            having: [ISO.`9075`.Fragment],
            window: [ISO.`9075`.Fragment],
            order: [ISO.`9075`.Fragment],
            limit: _LimitClause?
        ) {
            self.isEmpty = isEmpty
            self.columns = columns
            self.isDistinct = distinct
            self.from = from
            self.joins = joins
            self.where = `where`
            self.group = group
            self.having = having
            self.window = window
            self.order = order
            self.limit = limit
        }

        init(clauses: _SelectClauses) {
            self.clauses = clauses
        }
    }
}

extension SQL.Select where Joins == () {
    @_disfavoredOverload
    public init(_ value: Columns)
    where Columns: SQL.Query.Expression, Columns.QueryValue: SQL.Query.Representable, From == SQL.Columns.Values<Columns> {
        self.init(clauses: _SelectClauses())
        columns = $_isSelecting.withValue(true) { [value.queryFragment] }
        clauses.valuesElements = SQL.Layout.elements(for: Columns.QueryValue.self)
    }

    @_disfavoredOverload
    public init<each Value: SQL.Query.Expression>(
        _ values: repeat each Value
    )
    where
        Columns == (repeat (each Value).QueryValue),
        repeat (each Value).QueryValue: SQL.Query.Representable,
        From == SQL.Columns.Values<(repeat (each Value).QueryValue)>
    {
        self.init(clauses: _SelectClauses())
        columns = $_isSelecting.withValue(true) {
            var columns: [ISO.`9075`.Fragment] = []
            for value in repeat each values {
                columns.append(value.queryFragment)
            }
            return columns
        }
        clauses.valuesElements = SQL.Layout.elements(
            for: repeat ((each Value).QueryValue).self
        )
    }

    package init(
        valuesColumns valueColumns: [ISO.`9075`.Fragment],
        elements: [SQL.Layout],
        from: ISO.`9075`.Fragment,
        isEmpty: Bool = false
    ) {
        self.init(clauses: _SelectClauses())
        self.isEmpty = isEmpty
        columns = valueColumns
        clauses.from = from
        clauses.valuesElements = elements
    }

    package var _valuesElements: [SQL.Layout] {
        clauses.valuesElements
    }

    public func `where`<each C: SQL.Query.Expression>(
        @SQL.Query.Builder<Bool>
        _ predicate: (repeat SQL.Columns.Values<each C>) -> [ISO.`9075`.Fragment]
    ) -> Self
    where From == SQL.Columns.Values<(repeat each C)> {
        var select = self
        let columns: (repeat SQL.Columns.Values<each C>) = _valuesColumns { range in
            guard range.upperBound <= clauses.columns.count else {
                preconditionFailure("Could not determine the columns for value at position \(range.lowerBound)")
            }
            return Array(clauses.columns[range])
        }
        select.where.append(contentsOf: predicate(repeat each columns))
        return select
    }

    public func order<each C: SQL.Query.Expression>(
        @SQL.Query.Builder<()>
        by ordering: (repeat SQL.Columns.Values<each C>) -> [ISO.`9075`.Fragment]
    ) -> Self
    where From == SQL.Columns.Values<(repeat each C)> {
        var select = self
        let columns: (repeat SQL.Columns.Values<each C>) = _valuesColumns { range in
            range.map { "\(raw: $0 + 1)" }
        }
        select.order.append(contentsOf: ordering(repeat each columns))
        return select
    }

    package func _where(_ predicate: ISO.`9075`.Fragment) -> Self {
        var select = self
        select.where.append(predicate)
        return select
    }

    package func _order(_ ordering: ISO.`9075`.Fragment) -> Self {
        var select = self
        select.order.append(ordering)
        return select
    }
}

package func _valuesColumns<each C: SQL.Query.Expression>(
    at columns: (Range<Int>) -> [ISO.`9075`.Fragment]
) -> (repeat SQL.Columns.Values<each C>) {
    var index = 0
    func column<Value: SQL.Query.Expression>(_: Value.Type) -> SQL.Columns.Values<Value> {
        let width = Value._columnWidth
        defer { index += width }
        return SQL.Columns.Values(columns: columns(index..<index + width))
    }
    return (repeat column((each C).self))
}

extension SQL.Select {
    public func distinct() -> Self {
        var select = self
        select.isDistinct = true
        return select
    }

    public func window(_ name: String, as definition: ISO.`9075`.Fragment) -> Self {
        var select = self
        select.window.append("\(quote: name) AS (\(definition))")
        return select
    }

    public func limit<each J: SQL.Table>(_ maxLength: (some SQL.Query.Expression<Int>)?) -> Self
    where Joins == (repeat each J) {
        _limit(maxLength?.queryFragment)
    }

    public func offset<each J: SQL.Table>(_ offset: (some SQL.Query.Expression<Int>)?) -> Self
    where Joins == (repeat each J) {
        _offset(offset?.queryFragment)
    }

    fileprivate func _limit(_ maxLength: ISO.`9075`.Fragment?) -> Self {
        guard let maxLength else { return self }
        var select = self
        select.limit = _LimitClause(maxLength: maxLength, offset: select.limit?.offset)
        return select
    }

    fileprivate func _offset(_ offset: ISO.`9075`.Fragment?) -> Self {
        guard let offset else { return self }
        var select = self
        select.limit = _LimitClause(maxLength: select.limit?.maxLength, offset: offset)
        return select
    }
}

extension SQL.Select where From: SQL.Table {
    init(isEmpty: Bool = false, where: [ISO.`9075`.Fragment] = []) {
        self.isEmpty = isEmpty
        self.where = `where`
    }

    public func select<C: SQL.Query.Expression>(
        _ selection: KeyPath<From.TableColumns, C>
    ) -> SQL.Select<C.QueryValue, From, ()>
    where Columns == (), C.QueryValue: SQL.Query.Representable, Joins == () {
        select { $0[keyPath: selection] }
    }

    public func select<C1: SQL.Query.Representable, each C2: SQL.Query.Representable, C3: SQL.Query.Expression>(
        _ selection: KeyPath<From.TableColumns, C3>
    ) -> SQL.Select<(C1, repeat each C2, C3.QueryValue), From, ()>
    where Columns == (C1, repeat each C2), C3.QueryValue: SQL.Query.Representable, Joins == () {
        select { $0[keyPath: selection] }
    }

    public func select<C: SQL.Query.Expression, each J: SQL.Table>(
        _ selection: ((From.TableColumns, repeat (each J).TableColumns)) -> C
    ) -> SQL.Select<C.QueryValue, From, Joins>
    where Columns == (), C.QueryValue: SQL.Query.Representable, Joins == (repeat each J) {
        _select(selection)
    }

    @_disfavoredOverload
    public func select<C: SQL.Query.Expression, each J: SQL.Table>(
        _ selection: (From.TableColumns, repeat (each J).TableColumns) -> C
    ) -> SQL.Select<C.QueryValue, From, Joins>
    where Columns == (), C.QueryValue: SQL.Query.Representable, Joins == (repeat each J) {
        _select(selection)
    }

    public func select<C1: SQL.Query.Representable, each C2: SQL.Query.Representable, C3: SQL.Query.Expression, each J: SQL.Table>(
        _ selection: ((From.TableColumns, repeat (each J).TableColumns)) -> C3
    ) -> SQL.Select<(C1, repeat each C2, C3.QueryValue), From, Joins>
    where Columns == (C1, repeat each C2), C3.QueryValue: SQL.Query.Representable, Joins == (repeat each J) {
        _select(selection)
    }

    @_disfavoredOverload
    public func select<C1: SQL.Query.Representable, each C2: SQL.Query.Representable, C3: SQL.Query.Expression, each J: SQL.Table>(
        _ selection: (From.TableColumns, repeat (each J).TableColumns) -> C3
    ) -> SQL.Select<(C1, repeat each C2, C3.QueryValue), From, Joins>
    where Columns == (C1, repeat each C2), C3.QueryValue: SQL.Query.Representable, Joins == (repeat each J) {
        _select(selection)
    }

    public func select<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Expression,
        C3: SQL.Query.Expression,
        each C4: SQL.Query.Expression,
        each J: SQL.Table
    >(
        _ selection: ((From.TableColumns, repeat (each J).TableColumns)) -> (C2, C3, repeat each C4)
    )
        -> SQL.Select<
            (repeat each C1, C2.QueryValue, C3.QueryValue, repeat (each C4).QueryValue),
            From,
            Joins
        >
    where
        Columns == (repeat each C1),
        C2.QueryValue: SQL.Query.Representable,
        C3.QueryValue: SQL.Query.Representable,
        repeat (each C4).QueryValue: SQL.Query.Representable,
        Joins == (repeat each J)
    {
        _select(selection)
    }

    @_disfavoredOverload
    public func select<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Expression,
        C3: SQL.Query.Expression,
        each C4: SQL.Query.Expression,
        each J: SQL.Table
    >(
        _ selection: (From.TableColumns, repeat (each J).TableColumns) -> (C2, C3, repeat each C4)
    )
        -> SQL.Select<
            (repeat each C1, C2.QueryValue, C3.QueryValue, repeat (each C4).QueryValue),
            From,
            Joins
        >
    where
        Columns == (repeat each C1),
        C2.QueryValue: SQL.Query.Representable,
        C3.QueryValue: SQL.Query.Representable,
        repeat (each C4).QueryValue: SQL.Query.Representable,
        Joins == (repeat each J)
    {
        _select(selection)
    }

    private func _select<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Expression,
        each J: SQL.Table
    >(
        _ selection: ((From.TableColumns, repeat (each J).TableColumns)) -> (repeat each C2)
    ) -> SQL.Select<(repeat each C1, repeat (each C2).QueryValue), From, (repeat each J)>
    where
        Columns == (repeat each C1),
        repeat (each C2).QueryValue: SQL.Query.Representable,
        Joins == (repeat each J)
    {
        SQL.Select<(repeat each C1, repeat (each C2).QueryValue), From, (repeat each J)>(
            isEmpty: isEmpty,
            distinct: isDistinct,
            columns: columns
                + $_isSelecting.withValue(true) {
                    Array(repeat each selection((From.columns, repeat (each J).columns)))
                },
            from: from,
            joins: joins,
            where: `where`,
            group: group,
            having: having,
            window: window,
            order: order,
            limit: limit
        )
    }

    @_documentation(visibility: private)
    public func join<each C1: SQL.Query.Representable, each C2: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C1, repeat each C2), From, F>
    where Columns == (repeat each C1), Joins == () {
        let other = other.select()
        let join = _JoinClause(
            operator: nil,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint((From.columns, F.columns))
        )
        return SQL.Select<(repeat each C1, repeat each C2), From, F>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J1: SQL.Table,
        each J2: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, (repeat each J2)>,
        on constraint: (
            (
                From.TableColumns, repeat (each J1).TableColumns, F.TableColumns,
                repeat (each J2).TableColumns
            )
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C1, repeat each C2), From, (repeat each J1, F, repeat each J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        let other = other.select()
        let join = _JoinClause(
            operator: nil,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J1).columns, F.columns, repeat (each J2).columns)
            )
        )
        return SQL.Select<(repeat each C1, repeat each C2), From, (repeat each J1, F, repeat each J2)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    package func _join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        _ other: SQL.Select<(repeat each C), F, (repeat each J)>,
        constraint: SQL.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From, (F, repeat each J)>
    where Columns == (), Joins == () {
        SQL.Select<(repeat each C), From, (F, repeat each J)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins
                + [
                    _JoinClause(
                        operator: nil,
                        tableReference: other.tableReference,
                        table: F.self,
                        constraint: constraint
                    )
                ] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @_disfavoredOverload
    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: (
            (From.TableColumns, repeat (each J).TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C1, repeat each C2), From, (repeat each J, F)>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        let other = other.select()
        let join = _JoinClause(
            operator: nil,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J).columns, F.columns)
            )
        )
        return SQL.Select<(repeat each C1, repeat each C2), From, (repeat each J, F)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<QueryValue, From, (F, repeat each J)> where QueryValue: SQL.Query.Representable {
        let other = other.select()
        let join = _JoinClause(
            operator: nil,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, F.columns, repeat (each J).columns)
            )
        )
        return SQL.Select<QueryValue, From, (F, repeat each J)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table>(
        _ other: some SQL.SelectStatementOf<F>,
        on constraint: (
            (From.TableColumns, Joins.TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(), From, (Joins, F)> where Joins: SQL.Table {
        let other = other.select()
        let join = _JoinClause(
            operator: nil,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, Joins.columns, F.columns)
            )
        )
        return SQL.Select<(), From, (Joins, F)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    public func join<each C1: SQL.Query.Representable, each C2: SQL.Query.Representable, F: SQL.Table>(
        left other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C1, repeat (each C2)._Optionalized), From, F._Optionalized>
    where Columns == (repeat each C1), Joins == () {
        let other = other.select()
        let join = _JoinClause(
            operator: .left,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint((From.columns, F.columns))
        )
        return SQL.Select<(repeat each C1, repeat (each C2)._Optionalized), From, F._Optionalized>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(left:on:)")
    public func leftJoin<each C1: SQL.Query.Representable, each C2: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C1, repeat (each C2)._Optionalized), From, F._Optionalized>
    where Columns == (repeat each C1), Joins == () {
        join(left: other, on: constraint)
    }

    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J1: SQL.Table,
        each J2: SQL.Table
    >(
        left other: some SQL.Query.Select<(repeat each C2), F, (repeat each J2)>,
        on constraint: (
            (
                From.TableColumns, repeat (each J1).TableColumns, F.TableColumns,
                repeat (each J2).TableColumns
            )
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat each C1, repeat (each C2)._Optionalized),
            From,
            (repeat each J1, F._Optionalized, repeat (each J2)._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        let other = other.select()
        let join = _JoinClause(
            operator: .left,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J1).columns, F.columns, repeat (each J2).columns)
            )
        )
        return SQL.Select<
            (repeat each C1, repeat (each C2)._Optionalized),
            From,
            (repeat each J1, F._Optionalized, repeat (each J2)._Optionalized)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @available(*, deprecated, renamed: "join(left:on:)")
    public func leftJoin<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J1: SQL.Table,
        each J2: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, (repeat each J2)>,
        on constraint: (
            (
                From.TableColumns, repeat (each J1).TableColumns, F.TableColumns,
                repeat (each J2).TableColumns
            )
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat each C1, repeat (each C2)._Optionalized),
            From,
            (repeat each J1, F._Optionalized, repeat (each J2)._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        let other = other.select()
        let join = _JoinClause(
            operator: .left,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J1).columns, F.columns, repeat (each J2).columns)
            )
        )
        return SQL.Select<
            (repeat each C1, repeat (each C2)._Optionalized),
            From,
            (repeat each J1, F._Optionalized, repeat (each J2)._Optionalized)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        left other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: (
            (From.TableColumns, repeat (each J).TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat each C1, repeat (each C2)._Optionalized),
            From,
            (repeat each J, F._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J) {
        let other = other.select()
        let join = _JoinClause(
            operator: .left,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J).columns, F.columns)
            )
        )
        return SQL.Select<
            (repeat each C1, repeat (each C2)._Optionalized),
            From,
            (repeat each J, F._Optionalized)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(left:on:)")
    public func leftJoin<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: (
            (From.TableColumns, repeat (each J).TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat each C1, repeat (each C2)._Optionalized),
            From,
            (repeat each J, F._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J) {
        join(left: other, on: constraint)
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table, each J: SQL.Table>(
        left other: some SQL.Query.Select<(), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<QueryValue, From, (F._Optionalized, repeat (each J)._Optionalized)>
    where QueryValue: SQL.Query.Representable {
        let other = other.select()
        let join = _JoinClause(
            operator: .left,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, F.columns, repeat (each J).columns)
            )
        )
        return SQL.Select<QueryValue, From, (F._Optionalized, repeat (each J)._Optionalized)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(left:on:)")
    public func leftJoin<F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<QueryValue, From, (F._Optionalized, repeat (each J)._Optionalized)>
    where QueryValue: SQL.Query.Representable {
        join(left: other, on: constraint)
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table>(
        left other: some SQL.SelectStatementOf<F>,
        on constraint: (
            (From.TableColumns, Joins.TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(), From, (Joins, F._Optionalized)>
    where Joins: SQL.Table {
        let other = other.select()
        let join = _JoinClause(
            operator: .left,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, Joins.columns, F.columns)
            )
        )
        return SQL.Select<(), From, (Joins, F._Optionalized)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(left:on:)")
    public func leftJoin<F: SQL.Table>(
        _ other: some SQL.SelectStatementOf<F>,
        on constraint: (
            (From.TableColumns, Joins.TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(), From, (Joins, F._Optionalized)>
    where Joins: SQL.Table {
        join(left: other, on: constraint)
    }

    @_documentation(visibility: private)
    public func join<each C1: SQL.Query.Representable, each C2: SQL.Query.Representable, F: SQL.Table>(
        right other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C1, repeat each C2), From._Optionalized, F>
    where Columns == (repeat each C1), Joins == () {
        let other = other.select()
        let join = _JoinClause(
            operator: .right,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint((From.columns, F.columns))
        )
        return SQL.Select<(repeat each C1, repeat each C2), From._Optionalized, F>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(right:on:)")
    public func rightJoin<each C1: SQL.Query.Representable, each C2: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C1, repeat each C2), From._Optionalized, F>
    where Columns == (repeat each C1), Joins == () {
        join(right: other, on: constraint)
    }

    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J1: SQL.Table,
        each J2: SQL.Table
    >(
        right other: some SQL.Query.Select<(repeat each C2), F, (repeat each J2)>,
        on constraint: (
            (
                From.TableColumns, repeat (each J1).TableColumns, F.TableColumns,
                repeat (each J2).TableColumns
            )
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat each C2),
            From._Optionalized,
            (repeat (each J1)._Optionalized, F, repeat each J2)
        >
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        let other = other.select()
        let join = _JoinClause(
            operator: .right,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J1).columns, F.columns, repeat (each J2).columns)
            )
        )
        return SQL.Select<
            (repeat (each C1)._Optionalized, repeat each C2),
            From._Optionalized,
            (repeat (each J1)._Optionalized, F, repeat each J2)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @available(*, deprecated, renamed: "join(right:on:)")
    public func rightJoin<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J1: SQL.Table,
        each J2: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, (repeat each J2)>,
        on constraint: (
            (
                From.TableColumns, repeat (each J1).TableColumns, F.TableColumns,
                repeat (each J2).TableColumns
            )
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat each C2),
            From._Optionalized,
            (repeat (each J1)._Optionalized, F, repeat each J2)
        >
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        let other = other.select()
        let join = _JoinClause(
            operator: .right,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J1).columns, F.columns, repeat (each J2).columns)
            )
        )
        return SQL.Select<
            (repeat (each C1)._Optionalized, repeat each C2),
            From._Optionalized,
            (repeat (each J1)._Optionalized, F, repeat each J2)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        right other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: (
            (From.TableColumns, repeat (each J).TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat each C2),
            From._Optionalized,
            (repeat (each J)._Optionalized, F)
        >
    where Columns == (repeat each C1), Joins == (repeat each J) {
        let other = other.select()
        let join = _JoinClause(
            operator: .right,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J).columns, F.columns)
            )
        )
        return SQL.Select<
            (repeat (each C1)._Optionalized, repeat each C2),
            From._Optionalized,
            (repeat (each J)._Optionalized, F)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(right:on:)")
    public func rightJoin<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: (
            (From.TableColumns, repeat (each J).TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat each C2),
            From._Optionalized,
            (repeat (each J)._Optionalized, F)
        >
    where Columns == (repeat each C1), Joins == (repeat each J) {
        join(right: other, on: constraint)
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table, each J: SQL.Table>(
        right other: some SQL.Query.Select<(), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<QueryValue, From._Optionalized, (F, repeat each J)>
    where QueryValue: SQL.Query.Representable {
        let other = other.select()
        let join = _JoinClause(
            operator: .right,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, F.columns, repeat (each J).columns)
            )
        )
        return SQL.Select<QueryValue, From._Optionalized, (F, repeat each J)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(right:on:)")
    public func rightJoin<F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<QueryValue, From._Optionalized, (F, repeat each J)>
    where QueryValue: SQL.Query.Representable {
        join(right: other, on: constraint)
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table>(
        right other: some SQL.SelectStatementOf<F>,
        on constraint: (
            (From.TableColumns, Joins.TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(), From._Optionalized, (Joins._Optionalized, F)>
    where Joins: SQL.Table {
        let other = other.select()
        let join = _JoinClause(
            operator: .right,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, Joins.columns, F.columns)
            )
        )
        return SQL.Select<(), From._Optionalized, (Joins._Optionalized, F)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(right:on:)")
    public func rightJoin<F: SQL.Table>(
        _ other: some SQL.SelectStatementOf<F>,
        on constraint: (
            (From.TableColumns, Joins.TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(), From._Optionalized, (Joins._Optionalized, F)>
    where Joins: SQL.Table {
        join(right: other, on: constraint)
    }

    @_documentation(visibility: private)
    public func join<each C1: SQL.Query.Representable, each C2: SQL.Query.Representable, F: SQL.Table>(
        full other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized), From._Optionalized,
            F._Optionalized
        >
    where Columns == (repeat each C1), Joins == () {
        let other = other.select()
        let join = _JoinClause(
            operator: .full,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint((From.columns, F.columns))
        )
        return SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized), From._Optionalized,
            F._Optionalized
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(full:on:)")
    public func fullJoin<each C1: SQL.Query.Representable, each C2: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized), From._Optionalized,
            F._Optionalized
        >
    where Columns == (repeat each C1), Joins == () {
        join(full: other, on: constraint)
    }

    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J1: SQL.Table,
        each J2: SQL.Table
    >(
        full other: some SQL.Query.Select<(repeat each C2), F, (repeat each J2)>,
        on constraint: (
            (
                From.TableColumns, repeat (each J1).TableColumns, F.TableColumns,
                repeat (each J2).TableColumns
            )
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized),
            From._Optionalized,
            (repeat (each J1)._Optionalized, F._Optionalized, repeat (each J2)._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        let other = other.select()
        let join = _JoinClause(
            operator: .full,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J1).columns, F.columns, repeat (each J2).columns)
            )
        )
        return SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized),
            From._Optionalized,
            (repeat (each J1)._Optionalized, F._Optionalized, repeat (each J2)._Optionalized)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @available(*, deprecated, renamed: "join(full:on:)")
    public func fullJoin<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J1: SQL.Table,
        each J2: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, (repeat each J2)>,
        on constraint: (
            (
                From.TableColumns, repeat (each J1).TableColumns, F.TableColumns,
                repeat (each J2).TableColumns
            )
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized),
            From._Optionalized,
            (repeat (each J1)._Optionalized, F._Optionalized, repeat (each J2)._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        join(full: other, on: constraint)
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        full other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: (
            (From.TableColumns, repeat (each J).TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized),
            From._Optionalized,
            (repeat (each J)._Optionalized, F._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J) {
        let other = other.select()
        let join = _JoinClause(
            operator: .full,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, repeat (each J).columns, F.columns)
            )
        )
        return SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized),
            From._Optionalized,
            (repeat (each J)._Optionalized, F._Optionalized)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(full:on:)")
    public func fullJoin<
        each C1: SQL.Query.Representable,
        each C2: SQL.Query.Representable,
        F: SQL.Table,
        each J: SQL.Table
    >(
        _ other: some SQL.Query.Select<(repeat each C2), F, ()>,
        on constraint: (
            (From.TableColumns, repeat (each J).TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C1)._Optionalized, repeat (each C2)._Optionalized),
            From._Optionalized,
            (repeat (each J)._Optionalized, F._Optionalized)
        >
    where Columns == (repeat each C1), Joins == (repeat each J) {
        join(full: other, on: constraint)
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table, each J: SQL.Table>(
        full other: some SQL.Query.Select<(), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<QueryValue, From._Optionalized, (F._Optionalized, repeat (each J)._Optionalized)>
    where QueryValue: SQL.Query.Representable {
        let other = other.select()
        let join = _JoinClause(
            operator: .full,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, F.columns, repeat (each J).columns)
            )
        )
        return SQL.Select<
            QueryValue, From._Optionalized, (F._Optionalized, repeat (each J)._Optionalized)
        >(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(full:on:)")
    public func fullJoin<F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<QueryValue, From._Optionalized, (F._Optionalized, repeat (each J)._Optionalized)>
    where QueryValue: SQL.Query.Representable {
        join(full: other, on: constraint)
    }

    @_disfavoredOverload
    @_documentation(visibility: private)
    public func join<F: SQL.Table>(
        full other: some SQL.SelectStatementOf<F>,
        on constraint: (
            (From.TableColumns, Joins.TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(), From._Optionalized, (Joins._Optionalized, F._Optionalized)>
    where Joins: SQL.Table {
        let other = other.select()
        let join = _JoinClause(
            operator: .full,
            tableReference: other.tableReference,
            table: F.self,
            constraint: constraint(
                (From.columns, Joins.columns, F.columns)
            )
        )
        return SQL.Select<(), From._Optionalized, (Joins._Optionalized, F._Optionalized)>(
            isEmpty: isEmpty || other.isEmpty,
            distinct: isDistinct || other.isDistinct,
            columns: columns + other.columns,
            from: from,
            joins: joins + [join] + other.joins,
            where: `where` + other.where,
            group: group + other.group,
            having: having + other.having,
            window: window + other.window,
            order: order + other.order,
            limit: other.limit ?? limit
        )
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(full:on:)")
    public func fullJoin<F: SQL.Table>(
        _ other: some SQL.SelectStatementOf<F>,
        on constraint: (
            (From.TableColumns, Joins.TableColumns, F.TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(), From._Optionalized, (Joins._Optionalized, F._Optionalized)>
    where Joins: SQL.Table {
        join(full: other, on: constraint)
    }

    public func `where`(
        _ keyPath: KeyPath<From.TableColumns, some SQL.Query.Expression<some _OptionalPromotable<Bool?>>>
    ) -> Self
    where Joins == () {
        var select = self
        select.where.append(From.columns[keyPath: keyPath].queryFragment)
        return select
    }

    @_disfavoredOverload
    public func `where`<each J: SQL.Table>(
        _ predicate: (From.TableColumns, repeat (each J).TableColumns) -> some SQL.Query.Expression<
            some _OptionalPromotable<Bool?>
        >
    ) -> Self
    where Joins == (repeat each J) {
        var select = self
        select.where.append(predicate(From.columns, repeat (each J).columns).queryFragment)
        return select
    }

    public func `where`<each J: SQL.Table>(
        @SQL.Query.Builder<Bool>
        _ predicate: (From.TableColumns, repeat (each J).TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins == (repeat each J) {
        var select = self
        select.where.append(contentsOf: predicate(From.columns, repeat (each J).columns))
        return select
    }

    @_disfavoredOverload
    public func `where`(
        _ predicate: (From.TableColumns, Joins.TableColumns) -> some SQL.Query.Expression<
            some _OptionalPromotable<Bool?>
        >
    ) -> Self
    where Joins: SQL.Table {
        var select = self
        select.where.append(predicate(From.columns, Joins.columns).queryFragment)
        return select
    }

    public func `where`(
        @SQL.Query.Builder<Bool>
        _ predicate: (From.TableColumns, Joins.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins: SQL.Table {
        var select = self
        select.where.append(contentsOf: predicate(From.columns, Joins.columns))
        return select
    }

    public func and(_ other: SQL.Where<From>) -> Self {
        var select = self
        select.where = (select.where + other.predicates).removingDuplicates()
        return select
    }

    public func or(_ other: SQL.Where<From>) -> Self {
        var select = self
        if select.where.isEmpty {
            select.where = other.predicates
        } else {
            select.where = [
                """
                (\(select.where.joined(separator: " AND ")) \
                OR \
                \(other.predicates.joined(separator: " AND ")))
                """
            ]
        }
        return select
    }

    @_disfavoredOverload
    public func group<C: SQL.Query.Expression, each J: SQL.Table>(
        by grouping: (From.TableColumns, repeat (each J).TableColumns) -> C
    ) -> Self where Joins == (repeat each J) {
        _group(by: grouping)
    }

    public func group<
        C1: SQL.Query.Expression,
        C2: SQL.Query.Expression,
        each C3: SQL.Query.Expression,
        each J: SQL.Table
    >(
        by grouping: (From.TableColumns, repeat (each J).TableColumns) -> (C1, C2, repeat each C3)
    ) -> Self where Joins == (repeat each J) {
        _group(by: grouping)
    }

    public func group<C: SQL.Query.Expression>(
        by grouping: (From.TableColumns, Joins.TableColumns) -> C
    ) -> Self where Joins: SQL.Table {
        _group(by: grouping)
    }

    public func group<
        C1: SQL.Query.Expression,
        C2: SQL.Query.Expression,
        each C3: SQL.Query.Expression
    >(
        by grouping: (From.TableColumns, Joins.TableColumns) -> (C1, C2, repeat each C3)
    ) -> Self where Joins: SQL.Table {
        _group(by: grouping)
    }

    @_disfavoredOverload
    private func _group<
        each C: SQL.Query.Expression,
        each J: SQL.Table
    >(
        by grouping: (From.TableColumns, repeat (each J).TableColumns) -> (repeat each C)
    ) -> Self where Joins == (repeat each J) {
        var select = self
        select.group
            .append(
                contentsOf: Array(repeat each grouping(From.columns, repeat (each J).columns))
            )
        return select
    }

    private func _group<each C: SQL.Query.Expression>(
        by grouping: (From.TableColumns, Joins.TableColumns) -> (repeat each C)
    ) -> Self where Joins: SQL.Table {
        var select = self
        select.group
            .append(
                contentsOf: Array(repeat each grouping(From.columns, Joins.columns))
            )
        return select
    }

    @_disfavoredOverload
    public func having<each J: SQL.Table>(
        _ predicate: (From.TableColumns, repeat (each J).TableColumns) -> some SQL.Query.Expression<
            some _OptionalPromotable<Bool?>
        >
    ) -> Self
    where Joins == (repeat each J) {
        var select = self
        select.having.append(predicate(From.columns, repeat (each J).columns).queryFragment)
        return select
    }

    public func having<each J: SQL.Table>(
        @SQL.Query.Builder<Bool>
        _ predicate: (From.TableColumns, repeat (each J).TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins == (repeat each J) {
        var select = self
        select.having.append(contentsOf: predicate(From.columns, repeat (each J).columns))
        return select
    }

    @_disfavoredOverload
    public func having(
        _ predicate: (From.TableColumns, Joins.TableColumns) -> some SQL.Query.Expression<
            some _OptionalPromotable<Bool?>
        >
    ) -> Self
    where Joins: SQL.Table {
        var select = self
        select.having.append(predicate(From.columns, Joins.columns).queryFragment)
        return select
    }

    public func having(
        @SQL.Query.Builder<Bool>
        _ predicate: (From.TableColumns, Joins.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins: SQL.Table {
        var select = self
        select.having.append(contentsOf: predicate(From.columns, Joins.columns))
        return select
    }

    public func order(by ordering: KeyPath<From.TableColumns, some SQL.Query.Expression>) -> Self
    where Joins == () {
        var select = self
        select.order.append(From.columns[keyPath: ordering].queryFragment)
        return select
    }

    public func order<each J: SQL.Table>(
        @SQL.Query.Builder<()>
        by ordering: (From.TableColumns, repeat (each J).TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins == (repeat each J) {
        var select = self
        select.order.append(contentsOf: ordering(From.columns, repeat (each J).columns))
        return select
    }

    public func order(
        @SQL.Query.Builder<()>
        by ordering: (From.TableColumns, Joins.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins: SQL.Table {
        var select = self
        select.order.append(contentsOf: ordering(From.columns, Joins.columns))
        return select
    }

    public func limit<each J: SQL.Table>(
        @SQL.Query.Builder<Int>
        _ maxLength: (From.TableColumns, repeat (each J).TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins == (repeat each J) {
        _limit(maxLength(From.columns, repeat (each J).columns).last)
    }

    public func limit(
        @SQL.Query.Builder<Int>
        _ maxLength: (From.TableColumns, Joins.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins: SQL.Table {
        _limit(maxLength(From.columns, Joins.columns).last)
    }

    public func offset<each J: SQL.Table>(
        @SQL.Query.Builder<Int>
        _ offset: (From.TableColumns, repeat (each J).TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins == (repeat each J) {
        _offset(offset(From.columns, repeat (each J).columns).last)
    }

    public func offset(
        @SQL.Query.Builder<Int>
        _ offset: (From.TableColumns, Joins.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self
    where Joins: SQL.Table {
        _offset(offset(From.columns, Joins.columns).last)
    }

    public func count<each J: SQL.Table>() -> SQL.Select<Int, From, Joins>
    where Columns == (), Joins == (repeat each J) {
        select { _ in .count() }
    }

    public func count<each J: SQL.Table, Filter: SQL.Query.Expression<Bool>>(
        filter: (From.TableColumns, repeat (each J).TableColumns) -> Filter
    ) -> SQL.Select<Int, From, Joins>
    where Columns == (), Joins == (repeat each J) {
        let filter = filter(From.columns, repeat (each J).columns)
        return select { _ in .count(filter: filter) }
    }

    public func count<C1: SQL.Query.Representable, each C2: SQL.Query.Representable, each J: SQL.Table>()
        -> SQL.Select<
            (C1, repeat each C2, Int), From, (repeat each J)
        >
    where Columns == (C1, repeat each C2), Joins == (repeat each J) {
        select { _ in .count() }
    }

    public func count<C1: SQL.Query.Representable, each C2: SQL.Query.Representable, each J: SQL.Table, Filter: SQL.Query.Expression<Bool>>(
        filter: (From.TableColumns, repeat (each J).TableColumns) -> Filter
    )
        -> SQL.Select<
            (C1, repeat each C2, Int), From, (repeat each J)
        >
    where Columns == (C1, repeat each C2), Joins == (repeat each J) {
        let filter = filter(From.columns, repeat (each J).columns)
        return select { _ in .count(filter: filter) }
    }

    public func count() -> SQL.Select<Int, From, Joins>
    where Columns == (), Joins: SQL.Table {
        select { _, _ in .count() }
    }

    public func count<Filter: SQL.Query.Expression<Bool>>(
        filter: (From.TableColumns, Joins.TableColumns) -> Filter
    ) -> SQL.Select<Int, From, Joins>
    where Columns == (), Joins: SQL.Table {
        let filter = filter(From.columns, Joins.columns)
        return select { _, _ in .count(filter: filter) }
    }

    public func count<C1: SQL.Query.Representable, each C2: SQL.Query.Representable>()
        -> SQL.Select<
            (C1, repeat each C2, Int), From, Joins
        >
    where Columns == (C1, repeat each C2), Joins: SQL.Table {
        select { _, _ in .count() }
    }

    public func count<C1: SQL.Query.Representable, each C2: SQL.Query.Representable, Filter: SQL.Query.Expression<Bool>>(
        filter: (From.TableColumns, Joins.TableColumns) -> Filter
    )
        -> SQL.Select<
            (C1, repeat each C2, Int), From, Joins
        >
    where Columns == (C1, repeat each C2), Joins: SQL.Table {
        let filter = filter(From.columns, Joins.columns)
        return select { _, _ in .count(filter: filter) }
    }

    public func map<each C1: SQL.Query.Representable, each C2: SQL.Query.Expression>(
        _ transform: (repeat SQL.Expression<each C1>) -> (repeat each C2)
    ) -> SQL.Select<(repeat (each C2).QueryValue), From, Joins>
    where
        QueryValue == (repeat each C1),
        repeat (each C2).QueryValue: SQL.Query.Representable
    {
        var iterator = columns.makeIterator()
        func next<Element>() -> SQL.Expression<Element> {
            guard let column = iterator.next() else {
                preconditionFailure("a selection has one column for each of its values")
            }
            return SQL.Expression(column)
        }
        return SQL.Select<(repeat (each C2).QueryValue), From, Joins>(
            isEmpty: isEmpty,
            distinct: isDistinct,
            columns: Array(repeat each transform(repeat { _ in next() }((each C1).self))),
            from: from,
            joins: joins,
            where: `where`,
            group: group,
            having: having,
            window: window,
            order: order,
            limit: limit
        )
    }

    public var unscoped: SQL.Where<From> {
        From.unscoped
    }

    public var all: Self {
        self
    }

    public var none: Self {
        var select = self
        select.isEmpty = true
        return select
    }
}

public func + <
    each C1: SQL.Query.Representable,
    each C2: SQL.Query.Representable,
    From: SQL.Table,
    each J1: SQL.Table,
    each J2: SQL.Table
>(
    lhs: some SQL.Query.Select<(repeat each C1), From, (repeat each J1)>,
    rhs: some SQL.Query.Select<(repeat each C2), From, (repeat each J2)>
)
    -> SQL.Select<
        (repeat each C1, repeat each C2), From, (repeat each J1, repeat each J2)
    >
{
    let lhs = lhs.select()
    let rhs = rhs.select()
    return SQL.Select<
        (repeat each C1, repeat each C2), From, (repeat each J1, repeat each J2)
    >(
        isEmpty: lhs.isEmpty || rhs.isEmpty,
        distinct: lhs.isDistinct || rhs.isDistinct,
        columns: lhs.columns + rhs.columns,
        from: rhs.from ?? lhs.from,
        joins: lhs.joins + rhs.joins,
        where: (lhs.where + rhs.where).removingDuplicates(),
        group: (lhs.group + rhs.group).removingDuplicates(),
        having: (lhs.having + rhs.having).removingDuplicates(),
        window: (lhs.window + rhs.window).removingDuplicates(),
        order: (lhs.order + rhs.order).removingDuplicates(),
        limit: rhs.limit ?? lhs.limit
    )
}

extension SQL.Query.Select {
    public func `as`<Name: SQL.Alias>(
        _ alias: Name.Type
    ) -> SQL.Select<QueryValue, SQL.Aliased<From, Name>, Joins> {
        SQL.Select(clauses: select().clauses.aliasing(From.self, as: Name.self))
    }
}

@TaskLocal public var _isSelecting = false

extension SQL.Select: SQL.Query.Select where From: SQL.Table {
    public var _selectClauses: _SelectClauses {
        clauses
    }
}

extension SQL.Select: SQL.Query.Partial {
    public typealias QueryValue = Columns

    var _rendersFromClause: Bool {
        clauses.from != nil || From._fromTable != nil
    }

    public var query: ISO.`9075`.Fragment {
        guard !isEmpty else { return "" }
        var query: ISO.`9075`.Fragment = "SELECT"
        let fromTable = From._fromTable
        let columns =
            columns.isEmpty
            ? $_isSelecting.withValue(true) { fromTable.map { [$0.columns] } ?? [] }
                + joins.map { $0.tableColumns }
            : columns
        if isDistinct {
            query.append(" DISTINCT")
        }
        query.append(" \(columns.joined(separator: ", "))")
        if _rendersFromClause {
            query.append("\(.newline)FROM ")
            if let tableReference = clauses.from {
                query.append(tableReference)
            } else if let fromTable {
                query.append(fromTable.reference)
            }
        }
        if let tableAlias = fromTable?.alias {
            query.append(" AS \(quote: tableAlias)")
        }
        for join in joins {
            query.append("\(.newline)\(join)")
        }
        if !`where`.isEmpty {
            let `where`: ISO.`9075`.Fragment = `where`.map { "(\($0))" }.joined(separator: " AND ")
            query.append("\(.newline)WHERE \(`where`)")
        }
        if !group.isEmpty {
            query.append("\(.newline)GROUP BY \(group.joined(separator: ", "))")
        }
        if !having.isEmpty {
            let having: ISO.`9075`.Fragment = having.map { "(\($0))" }.joined(separator: " AND ")
            query.append("\(.newline)HAVING \(having)")
        }
        if !window.isEmpty {
            query.append("\(.newline)WINDOW \(window.joined(separator: ", "))")
        }
        if !order.isEmpty {
            query.append("\(.newline)ORDER BY \(order.joined(separator: ", "))")
        }
        if let limit {
            query.append("\(.newline)\(limit)")
        }
        return query
    }
}

extension SQL {
    public typealias SelectOf<From: SQL.Table, each Join: SQL.Table> =
        SQL.Select<(), From, (repeat each Join)>
}

extension SQL.Select {
    fileprivate var isEmpty: Bool {
        get { clauses.isEmpty }
        set { clauses.isEmpty = newValue }
        _modify { yield &clauses.isEmpty }
    }
    fileprivate var isDistinct: Bool {
        get { clauses.distinct }
        set { clauses.distinct = newValue }
        _modify { yield &clauses.distinct }
    }
    fileprivate var columns: [ISO.`9075`.Fragment] {
        get { clauses.columns }
        set { clauses.columns = newValue }
        _modify { yield &clauses.columns }
    }
    fileprivate var from: ISO.`9075`.Fragment? {
        get { clauses.from }
        set { clauses.from = newValue }
        _modify { yield &clauses.from }
    }
    fileprivate var joins: [_JoinClause] {
        get { clauses.joins }
        set { clauses.joins = newValue }
        _modify { yield &clauses.joins }
    }
    fileprivate var `where`: [ISO.`9075`.Fragment] {
        get { clauses.where }
        set { clauses.where = newValue }
        _modify { yield &clauses.where }
    }
    fileprivate var group: [ISO.`9075`.Fragment] {
        get { clauses.group }
        set { clauses.group = newValue }
        _modify { yield &clauses.group }
    }
    fileprivate var having: [ISO.`9075`.Fragment] {
        get { clauses.having }
        set { clauses.having = newValue }
        _modify { yield &clauses.having }
    }
    fileprivate var window: [ISO.`9075`.Fragment] {
        get { clauses.window }
        set { clauses.window = newValue }
        _modify { yield &clauses.window }
    }
    fileprivate var order: [ISO.`9075`.Fragment] {
        get { clauses.order }
        set { clauses.order = newValue }
        _modify { yield &clauses.order }
    }
    fileprivate var limit: _LimitClause? {
        get { clauses.limit }
        set { clauses.limit = newValue }
        _modify { yield &clauses.limit }
    }

    public var tableReference: ISO.`9075`.Fragment? {
        get { clauses.from }
        set { clauses.from = newValue }
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Values")
    public typealias ValuesColumns<Value> = SQL.Columns.Values<Value>
}

extension SQL.Select where From: SQL.Table {
    public subscript<
        each C: SQL.Query.Representable,
        each J: SQL.Table,
        S: SQL.Query.Select<(), From, ()>
    >(
        dynamicMember keyPath: KeyPath<From.Type, S>
    ) -> SQL.Select<Columns, From, Joins>
    where Columns == (repeat each C), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<C2, From, ()>>
    ) -> SQL.Select<(repeat each C1, C2), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3), From, ()>>
    ) -> SQL.Select<(repeat each C1, C2, C3), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4), From, ()>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4, C5), From, ()>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<C2, From, J2>>
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3), From, J2>>
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4), From, J2>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4, C5), From, J2>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<C2, From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.Type, SQL.Select<(C2, C3, C4, C5), From, (J2, J3)>>
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self + project(From.self, through: keyPath)
    }
}

extension SQL.Select where From: SQL.Draft {
    public subscript<
        each C: SQL.Query.Representable,
        each J: SQL.Table,
        S: SQL.Query.Select<(), From.SourceTable, ()>
    >(
        dynamicMember keyPath: KeyPath<From.SourceTable.Type, S>
    ) -> SQL.Select<Columns, From, Joins>
    where Columns == (repeat each C), Joins == (repeat each J) {
        self
            + SQL.Select<(), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).select().clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.SourceTable.Type, SQL.Select<C2, From.SourceTable, ()>>
    ) -> SQL.Select<(repeat each C1, C2), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<C2, From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3), From.SourceTable, ()>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<(C2, C3), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4), From.SourceTable, ()>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<(C2, C3, C4), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4, C5), From.SourceTable, ()>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, Joins>
    where Columns == (repeat each C1), Joins == (repeat each J) {
        self
            + SQL.Select<(C2, C3, C4, C5), From, ()>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<From.SourceTable.Type, SQL.Select<C2, From.SourceTable, J2>>
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<C2, From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3), From.SourceTable, J2>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3), From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4), From.SourceTable, J2>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4), From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4, C5), From.SourceTable, J2>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4, C5), From, J2>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C), Joins == (repeat each J1) {
        self
            + SQL.Select<(), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<C2, From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<C2, From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }

    public subscript<
        each C1: SQL.Query.Representable,
        C2: SQL.Query.Representable,
        C3: SQL.Query.Representable,
        C4: SQL.Query.Representable,
        C5: SQL.Query.Representable,
        each J1: SQL.Table,
        J2: SQL.Table,
        J3: SQL.Table
    >(
        dynamicMember keyPath: KeyPath<
            From.SourceTable.Type, SQL.Select<(C2, C3, C4, C5), From.SourceTable, (J2, J3)>
        >
    ) -> SQL.Select<(repeat each C1, C2, C3, C4, C5), From, (repeat each J1, J2, J3)>
    where Columns == (repeat each C1), Joins == (repeat each J1) {
        self
            + SQL.Select<(C2, C3, C4, C5), From, (J2, J3)>(clauses: project(From.SourceTable.self, through: keyPath).clauses)
    }
}
