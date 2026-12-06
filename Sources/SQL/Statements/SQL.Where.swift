// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075

extension SQL.Table {
    public static func `where`(
        _ keyPath: KeyPath<TableColumns, some SQL.Query.Expression<some _OptionalPromotable<Bool?>>>
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: [columns[keyPath: keyPath].queryFragment])
    }

    @_disfavoredOverload
    public static func `where`(
        _ predicate: (TableColumns) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: [predicate(columns).queryFragment])
    }

    public static func `where`(
        @SQL.Query.Builder<Bool> _ predicate: (TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: predicate(columns))
    }
}

extension SQL {
    @dynamicMemberLookup
    public struct Where<From: SQL.Table>: Sendable {
        var predicates: [ISO.`9075`.Fragment]
        var scope: Scope

        package init(predicates: [ISO.`9075`.Fragment] = [], scope: Scope = .default) {
            self.predicates = predicates
            self.scope = scope
        }
    }
}

extension SQL.Where {
    public static func + (lhs: Self, rhs: Self) -> Self {
        SQL.Where(predicates: (lhs.predicates + rhs.predicates).removingDuplicates())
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
        _ selection: KeyPath<From.TableColumns, C>
    ) -> SQL.Select<C.QueryValue, From, ()>
    where C.QueryValue: SQL.Query.Representable {
        select().select(selection)
    }

    public func select<C: SQL.Query.Expression>(
        _ selection: (From.TableColumns) -> C
    ) -> SQL.Select<C.QueryValue, From, ()>
    where C.QueryValue: SQL.Query.Representable {
        select().select(selection)
    }

    public func select<C1: SQL.Query.Expression, C2: SQL.Query.Expression, each C3: SQL.Query.Expression>(
        _ selection: (From.TableColumns) -> (C1, C2, repeat each C3)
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

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From, (F, repeat each J)> {
        select()._join(
            other.select(),
            constraint: SQL.Expression<Bool>(
                constraint((From.columns, F.columns, repeat (each J).columns)).queryFragment
            )
        )
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From, F> {
        select().join(other.select(), on: constraint)
    }

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        left other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        // swift-linter:disable:next intermediate binding then return
        // REASON: with the return type as context the type checker picks no overload of join; the binding lets it infer one.
        let joined = select().join(left: other.select(), on: constraint)  // swiftlint:disable:this direct_return
        return joined
    }

    @available(*, deprecated, renamed: "join(left:on:)")
    public func leftJoin<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        join(left: other, on: constraint)
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        left other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From, F._Optionalized> {
        select().join(left: other.select(), on: constraint)
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(left:on:)")
    public func leftJoin<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From, F._Optionalized> {
        join(left: other, on: constraint)
    }

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        right other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, (F, repeat each J)> {
        return select().join(right: other.select(), on: constraint) as SQL.Select<(repeat each C), From._Optionalized, (F, repeat each J)>
    }

    @available(*, deprecated, renamed: "join(right:on:)")
    public func rightJoin<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, (F, repeat each J)> {
        join(right: other, on: constraint)
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        right other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, F> {
        select().join(right: other.select(), on: constraint)
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(right:on:)")
    public func rightJoin<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, F> {
        join(right: other, on: constraint)
    }

    public func join<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        full other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From._Optionalized,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        // swift-linter:disable:next intermediate binding then return
        // REASON: with the return type as context the type checker picks no overload of join; the binding lets it infer one.
        let joined = select().join(full: other.select(), on: constraint)  // swiftlint:disable:this direct_return
        return joined
    }

    @available(*, deprecated, renamed: "join(full:on:)")
    public func fullJoin<each C: SQL.Query.Representable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.Query.Expression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From._Optionalized,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        join(full: other, on: constraint)
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.Query.Representable, F: SQL.Table>(
        full other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From._Optionalized, F._Optionalized> {
        select().join(full: other.select(), on: constraint)
    }

    @_documentation(visibility: private)
    @available(*, deprecated, renamed: "join(full:on:)")
    public func fullJoin<each C: SQL.Query.Representable, F: SQL.Table>(
        _ other: some SQL.Query.Select<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.Query.Expression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From._Optionalized, F._Optionalized> {
        join(full: other, on: constraint)
    }

    public func `where`(
        _ keyPath: KeyPath<From.TableColumns, some SQL.Query.Expression<some _OptionalPromotable<Bool?>>>
    ) -> Self {
        var `where` = self
        `where`.predicates.append(From.columns[keyPath: keyPath].queryFragment)
        return `where`
    }

    @_disfavoredOverload
    public func `where`(
        _ predicate: (From.TableColumns) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> Self {
        var `where` = self
        `where`.predicates.append(predicate(From.columns).queryFragment)
        return `where`
    }

    public func `where`(
        @SQL.Query.Builder<Bool> _ predicate: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> Self {
        var `where` = self
        `where`.predicates.append(contentsOf: predicate(From.columns))
        return `where`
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
            "NOT (\(predicates.isEmpty ? "1" : predicates.joined(separator: " AND ")))"
        ]
        return `where`
    }

    public func group<C: SQL.Query.Expression>(
        by grouping: (From.TableColumns) -> C
    ) -> SQL.Select<(), From, ()> {
        select().group(by: grouping)
    }

    public func group<C1: SQL.Query.Expression, C2: SQL.Query.Expression, each C3: SQL.Query.Expression>(
        by grouping: (From.TableColumns) -> (C1, C2, repeat each C3)
    ) -> SQL.SelectOf<From> {
        select().group(by: grouping)
    }

    public func having(
        _ predicate: (From.TableColumns) -> some SQL.Query.Expression<some _OptionalPromotable<Bool?>>
    ) -> SQL.SelectOf<From> {
        select().having(predicate)
    }

    public func order(
        by ordering: KeyPath<From.TableColumns, some SQL.Query.Expression>
    ) -> SQL.SelectOf<From> {
        select().order(by: ordering)
    }

    public func order(
        @SQL.Query.Builder<()>
        by ordering: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<From> {
        select().order(by: ordering)
    }

    public func limit(_ maxLength: (some SQL.Query.Expression<Int>)?) -> SQL.SelectOf<From> {
        select().limit(maxLength)
    }

    public func limit(
        @SQL.Query.Builder<Int>
        _ maxLength: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<From> {
        select().limit(maxLength)
    }

    public func offset(_ offset: (some SQL.Query.Expression<Int>)?) -> SQL.SelectOf<From> {
        select().offset(offset)
    }

    public func offset(
        @SQL.Query.Builder<Int>
        _ offset: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<From> {
        select().offset(offset)
    }

    public func count() -> SQL.Select<Int, From, ()> {
        select().count()
    }

    public func count<Filter: SQL.Query.Expression<Bool>>(
        filter: (From.TableColumns) -> Filter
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

    public var query: ISO.`9075`.Fragment {
        select().query
    }
}
