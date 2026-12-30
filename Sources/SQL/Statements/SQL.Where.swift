// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_2

extension SQL.Table {
    public static func `where`(
        _ keyPath: KeyPath<Definition, some SQL.Query.Expression<some _OptionalPromotable<Bool?>>>
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: [columns[keyPath: keyPath].fragment])
    }

    @_disfavoredOverload
    public static func `where`(
        _ predicate: (Definition) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: [predicate(columns).fragment])
    }

    public static func `where`(
        @SQL.Query.Builder<Bool> _ predicate: (Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: predicate(columns))
    }
}

extension SQL {
    @dynamicMemberLookup
    public struct Where<From: SQL.Table>: Sendable {
        var predicates: [ISO.`9075`.`2`.Fragment]
        var scope: Scope

        package init(predicates: [ISO.`9075`.`2`.Fragment] = [], scope: Scope = .default) {
            self.predicates = predicates
            self.scope = scope
        }
    }
}

extension SQL.Where {
    public static func + (lhs: Self, rhs: Self) -> Self {
        SQL.Where(
            predicates: (lhs.predicates + rhs.predicates).removingDuplicates(),
            scope: lhs.scope == .empty || rhs.scope == .empty ? .empty : lhs.scope
        )
    }

    public static subscript(dynamicMember keyPath: KeyPath<From.Type, Self>) -> Self {
        project(From.self, through: keyPath)
    }

    public subscript<each C: SQL.Query.Representable, each J: SQL.Table>(
        dynamicMember keyPath: KeyPath<
            From.Type, SQL.Select<(repeat each C), From, (repeat each J)>
        >
    ) -> SQL.Select<(repeat each C), From, (repeat each J)> {
        self + project(From.self, through: keyPath)
    }

    public subscript(dynamicMember keyPath: KeyPath<From.Type, Self>) -> Self {
        self + project(From.self, through: keyPath)
    }

    public subscript(
        dynamicMember keyPath: KeyPath<From.SourceTable.Type, SQL.Where<From.SourceTable>>
    ) -> Self
    where From: SQL.Draft {
        let projected = project(From.SourceTable.self, through: keyPath)
        return self + Self(predicates: projected.predicates, scope: projected.scope)
    }
}

extension SQL.Where: SQL.Query.Select {
    public typealias QueryValue = ()

    public func select() -> SQL.SelectOf<From> {
        let select: SQL.SelectOf<From>
        switch scope {
        case .default:
            select = SQL.Select(clauses: From.all._selectClauses)

        case .empty:
            select = SQL.Select(isEmpty: true, where: predicates)

        case .unscoped:
            select = SQL.Select()
        }
        return select.and(self)
    }

    public var _selectClauses: _SelectClauses {
        _SelectClauses(isEmpty: scope == .empty, where: predicates)
    }

    public func select<C: SQL.Query.Expression>(
        _ selection: KeyPath<From.Definition, C>
    ) -> SQL.Select<C.QueryValue, From, ()>
    where C.QueryValue: SQL.Query.Representable {
        select().select(selection)
    }

    public func select<C: SQL.Query.Expression>(
        _ selection: (From.Definition) -> C
    ) -> SQL.Select<C.QueryValue, From, ()>
    where C.QueryValue: SQL.Query.Representable {
        select().select(selection)
    }

    public func select<C1: SQL.Query.Expression, C2: SQL.Query.Expression, each C3: SQL.Query.Expression>(
        _ selection: (From.Definition) -> (C1, C2, repeat each C3)
    ) -> SQL.Select<(C1.QueryValue, C2.QueryValue, repeat (each C3).QueryValue), From, ()>
    where
        C1.QueryValue: SQL.Query.Representable,
        C2.QueryValue: SQL.Query.Representable,
        repeat (each C3).QueryValue: SQL.Query.Representable
    {
        select().select(selection)
    }

    public func distinct() -> SQL.SelectOf<From> {
        select().distinct()
    }

    private func joined<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        _ operator: _JoinClause.Operator?,
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: ((From.Definition, F.Definition, repeat (each J).Definition)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From, (F, repeat each J)> {
        select()._join(
            `operator`,
            other.select(),
            constraint: SQL.Expression<Bool>(
                constraint((From.columns, F.columns, repeat (each J).columns)).fragment
            )
        )
    }

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.Definition, F.Definition, repeat (each J).Definition)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From, (F, repeat each J)> {
        joined(nil, other, on: constraint)
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.Definition, F.Definition)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From, F> {
        select().join(other.select(), on: constraint)
    }

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        left other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.Definition, F.Definition, repeat (each J).Definition)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        SQL.Select(clauses: joined(.left, other, on: constraint).clauses)
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        left other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.Definition, F.Definition)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From, F._Optionalized> {
        select().join(left: other.select(), on: constraint)
    }

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        right other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.Definition, F.Definition, repeat (each J).Definition)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, (F, repeat each J)> {
        SQL.Select(clauses: joined(.right, other, on: constraint).clauses)
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        right other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.Definition, F.Definition)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, F> {
        select().join(right: other.select(), on: constraint)
    }

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        full other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.Definition, F.Definition, repeat (each J).Definition)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From._Optionalized,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        SQL.Select(clauses: joined(.full, other, on: constraint).clauses)
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        full other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.Definition, F.Definition)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From._Optionalized, F._Optionalized> {
        select().join(full: other.select(), on: constraint)
    }

    public func `where`(
        _ keyPath: KeyPath<From.Definition, some SQL.Query.Expression<some _OptionalPromotable<Bool?>>>
    ) -> Self {
        var `where` = self
        `where`.predicates.append(From.columns[keyPath: keyPath].fragment)
        return `where`
    }

    @_disfavoredOverload
    public func `where`(
        _ predicate: (From.Definition) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> Self {
        var `where` = self
        `where`.predicates.append(predicate(From.columns).fragment)
        return `where`
    }

    public func `where`(
        @SQL.Query.Builder<Bool> _ predicate: (From.Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> Self {
        Self(predicates: predicates + predicate(From.columns), scope: scope)
    }

    public static func && (lhs: Self, rhs: Self) -> Self {
        lhs.and(rhs)
    }

    public static func || (lhs: Self, rhs: Self) -> Self {
        lhs.or(rhs)
    }

    public static prefix func ! (where: Self) -> Self {
        `where`.not()
    }

    public func and(_ other: Self) -> Self {
        guard scope != .empty else { return self }
        guard other.scope != .empty else { return other }
        guard !predicates.isEmpty else { return other }
        guard !other.predicates.isEmpty else { return self }
        var `where` = self
        `where`.predicates = [
            """
            (\(`where`.predicates.joined(separator: " AND "))) \
            AND \
            (\(other.predicates.joined(separator: " AND ")))
            """
        ]
        return `where`
    }

    public func or(_ other: Self) -> Self {
        guard scope != .empty else { return other }
        guard other.scope != .empty else { return self }
        guard !predicates.isEmpty else { return other }
        guard !other.predicates.isEmpty else { return self }
        var `where` = self
        `where`.predicates = [
            """
            (\(`where`.predicates.joined(separator: " AND "))) \
            OR \
            (\(other.predicates.joined(separator: " AND ")))
            """
        ]
        return `where`
    }

    public func not() -> Self {
        var `where` = self
        `where`.predicates = [
            "NOT (\(predicates.isEmpty ? "TRUE" : predicates.joined(separator: " AND ")))"
        ]
        return `where`
    }

    public func group<C: SQL.Query.Expression>(
        by grouping: (From.Definition) -> C
    ) -> SQL.Select<(), From, ()> {
        select().group(by: grouping)
    }

    public func group<C1: SQL.Query.Expression, C2: SQL.Query.Expression, each C3: SQL.Query.Expression>(
        by grouping: (From.Definition) -> (C1, C2, repeat each C3)
    ) -> SQL.SelectOf<From> {
        select().group(by: grouping)
    }

    public func having(
        _ predicate: (From.Definition) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> SQL.SelectOf<From> {
        select().having(predicate)
    }

    public func order(
        by ordering: KeyPath<From.Definition, some SQL.Query.Expression<some _Orderable>>
    ) -> SQL.SelectOf<From> {
        select().order(by: ordering)
    }

    public func order(
        @SQL.Query.Builder<_OrderClause>
        by ordering: (From.Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> SQL.SelectOf<From> {
        select().order(by: ordering)
    }

    public func limit(_ maxLength: (some SQL.Query.Expression<Int>)?) -> SQL.SelectOf<From> {
        select().limit(maxLength)
    }

    public func limit(
        @SQL.Query.Builder<Int>
        _ maxLength: (From.Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> SQL.SelectOf<From> {
        select().limit(maxLength)
    }

    public func offset(_ offset: (some SQL.Query.Expression<Int>)?) -> SQL.SelectOf<From> {
        select().offset(offset)
    }

    public func offset(
        @SQL.Query.Builder<Int>
        _ offset: (From.Definition) -> [ISO.`9075`.`2`.Fragment]
    ) -> SQL.SelectOf<From> {
        select().offset(offset)
    }

    public func count() -> SQL.Select<Int, From, ()> {
        select().count()
    }

    public func count<Filter: SQL.Query.Expression<Bool>>(
        filter: (From.Definition) -> Filter
    ) -> SQL.Select<Int, From, ()> {
        select().count(filter: filter)
    }

    public func delete() -> SQL.DeleteOf<From> {
        SQL.Delete(
            isEmpty: scope == .empty,
            where: scope == .unscoped ? predicates : From.all._selectClauses.where + predicates
        )
    }

    public func update(set updates: (inout SQL.Updates<From>) -> Void) -> SQL.UpdateOf<From> {
        SQL.Update(
            isEmpty: scope == .empty,
            updates: SQL.Updates(updates),
            where: scope == .unscoped ? predicates : From.all._selectClauses.where + predicates
        )
    }

    public var query: ISO.`9075`.`2`.Fragment {
        select().query
    }
}

extension SQL.Where {
    public init<Input, each Property>(
        every _: (repeat each Property) -> Input,
        of _: Input,
        _ rows: Self...
    ) {
        self = rows.reduce(Self(), +)
    }
}

extension SQL.Where: Swift.Equatable where From: Swift.Equatable {}
extension SQL.Where: Swift.Hashable where From: Swift.Hashable {}
