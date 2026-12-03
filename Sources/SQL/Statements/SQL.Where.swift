// swift-format-ignore-file: AmbiguousTrailingClosureOverload

public import ISO_9075_Foundation

extension SQL.Table {
    public static func `where`(
        _ keyPath: KeyPath<TableColumns, some SQL.QueryExpression<some _OptionalPromotable<Bool?>>>
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: [columns[keyPath: keyPath].queryFragment])
    }

    @_disfavoredOverload
    public static func `where`(
        _ predicate: (TableColumns) -> some SQL.QueryExpression<some _OptionalPromotable<Bool?>>
    ) -> SQL.Where<Self> {
        SQL.Where(predicates: [predicate(columns).queryFragment])
    }

    public static func `where`(
        @SQL.QueryFragmentBuilder<Bool> _ predicate: (TableColumns) -> [ISO.`9075`.Fragment]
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

    public subscript<each C: SQL.QueryRepresentable, each J: SQL.Table>(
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
    where From: SQL.TableDraft {
        let projected = project(From.SourceTable.self, through: keyPath)
        return self + Self(predicates: projected.predicates, scope: projected.scope)
    }
}

extension SQL.Where: SQL.SelectStatement {
    public typealias QueryValue = ()

    public func asSelect() -> SQL.SelectOf<From> {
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

    public func select<C: SQL.QueryExpression>(
        _ selection: KeyPath<From.TableColumns, C>
    ) -> SQL.Select<C.QueryValue, From, ()>
    where C.QueryValue: SQL.QueryRepresentable {
        asSelect().select(selection)
    }

    public func select<C: SQL.QueryExpression>(
        _ selection: (From.TableColumns) -> C
    ) -> SQL.Select<C.QueryValue, From, ()>
    where C.QueryValue: SQL.QueryRepresentable {
        asSelect().select(selection)
    }

    public func select<C1: SQL.QueryExpression, C2: SQL.QueryExpression, each C3: SQL.QueryExpression>(
        _ selection: (From.TableColumns) -> (C1, C2, repeat each C3)
    ) -> SQL.Select<(C1.QueryValue, C2.QueryValue, repeat (each C3).QueryValue), From, ()>
    where
        C1.QueryValue: SQL.QueryRepresentable,
        C2.QueryValue: SQL.QueryRepresentable,
        repeat (each C3).QueryValue: SQL.QueryRepresentable
    {
        asSelect().select(selection)
    }

    public func distinct(_ isDistinct: Bool = true) -> SQL.SelectOf<From> {
        asSelect().distinct(isDistinct)
    }

    public func join<each C: SQL.QueryRepresentable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.QueryExpression<Bool>
    ) -> SQL.Select<(repeat each C), From, (F, repeat each J)> {
        asSelect()._join(
            other.asSelect(),
            constraint: SQL.SQLQueryExpression<Bool>(
                constraint((From.columns, F.columns, repeat (each J).columns)).queryFragment
            )
        )
    }

    @_documentation(visibility: private)
    public func join<each C: SQL.QueryRepresentable, F: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.QueryExpression<Bool>
    ) -> SQL.Select<(repeat each C), From, F> {
        asSelect().join(other.asSelect(), on: constraint)
    }

    public func leftJoin<each C: SQL.QueryRepresentable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.QueryExpression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        let joined = asSelect().leftJoin(other.asSelect(), on: constraint)
        return joined
    }

    @_documentation(visibility: private)
    public func leftJoin<each C: SQL.QueryRepresentable, F: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.QueryExpression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From, F._Optionalized> {
        asSelect().leftJoin(other.asSelect(), on: constraint)
    }

    public func rightJoin<each C: SQL.QueryRepresentable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.QueryExpression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, (F, repeat each J)> {
        let joined = asSelect().rightJoin(other.asSelect(), on: constraint)
        return joined
    }

    @_documentation(visibility: private)
    public func rightJoin<each C: SQL.QueryRepresentable, F: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.QueryExpression<Bool>
    ) -> SQL.Select<(repeat each C), From._Optionalized, F> {
        asSelect().rightJoin(other.asSelect(), on: constraint)
    }

    public func fullJoin<each C: SQL.QueryRepresentable, F: SQL.Table, each J: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, (repeat each J)>,
        on constraint: (
            (From.TableColumns, F.TableColumns, repeat (each J).TableColumns)
        ) -> some SQL.QueryExpression<Bool>
    )
        -> SQL.Select<
            (repeat (each C)._Optionalized),
            From._Optionalized,
            (F._Optionalized, repeat (each J)._Optionalized)
        >
    {
        let joined = asSelect().fullJoin(other.asSelect(), on: constraint)
        return joined
    }

    @_documentation(visibility: private)
    public func fullJoin<each C: SQL.QueryRepresentable, F: SQL.Table>(
        _ other: some SQL.SelectStatement<(repeat each C), F, ()>,
        on constraint: ((From.TableColumns, F.TableColumns)) -> some SQL.QueryExpression<Bool>
    ) -> SQL.Select<(repeat (each C)._Optionalized), From._Optionalized, F._Optionalized> {
        asSelect().fullJoin(other.asSelect(), on: constraint)
    }

    public func `where`(
        _ keyPath: KeyPath<From.TableColumns, some SQL.QueryExpression<some _OptionalPromotable<Bool?>>>
    ) -> Self {
        var `where` = self
        `where`.predicates.append(From.columns[keyPath: keyPath].queryFragment)
        return `where`
    }

    @_disfavoredOverload
    public func `where`(
        _ predicate: (From.TableColumns) -> some SQL.QueryExpression<some _OptionalPromotable<Bool?>>
    ) -> Self {
        var `where` = self
        `where`.predicates.append(predicate(From.columns).queryFragment)
        return `where`
    }

    public func `where`(
        @SQL.QueryFragmentBuilder<Bool> _ predicate: (From.TableColumns) -> [ISO.`9075`.Fragment]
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

    public func group<C: SQL.QueryExpression>(
        by grouping: (From.TableColumns) -> C
    ) -> SQL.Select<(), From, ()> {
        asSelect().group(by: grouping)
    }

    public func group<C1: SQL.QueryExpression, C2: SQL.QueryExpression, each C3: SQL.QueryExpression>(
        by grouping: (From.TableColumns) -> (C1, C2, repeat each C3)
    ) -> SQL.SelectOf<From> {
        asSelect().group(by: grouping)
    }

    public func having(
        _ predicate: (From.TableColumns) -> some SQL.QueryExpression<some _OptionalPromotable<Bool?>>
    ) -> SQL.SelectOf<From> {
        asSelect().having(predicate)
    }

    public func order(
        by ordering: KeyPath<From.TableColumns, some SQL.QueryExpression>
    ) -> SQL.SelectOf<From> {
        asSelect().order(by: ordering)
    }

    public func order(
        @SQL.QueryFragmentBuilder<()>
        by ordering: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<From> {
        asSelect().order(by: ordering)
    }

    public func limit(_ maxLength: (some SQL.QueryExpression<Int>)?) -> SQL.SelectOf<From> {
        asSelect().limit(maxLength)
    }

    public func limit(
        @SQL.QueryFragmentBuilder<Int>
        _ maxLength: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<From> {
        asSelect().limit(maxLength)
    }

    public func offset(_ offset: (some SQL.QueryExpression<Int>)?) -> SQL.SelectOf<From> {
        asSelect().offset(offset)
    }

    public func offset(
        @SQL.QueryFragmentBuilder<Int>
        _ offset: (From.TableColumns) -> [ISO.`9075`.Fragment]
    ) -> SQL.SelectOf<From> {
        asSelect().offset(offset)
    }

    public func count() -> SQL.Select<Int, From, ()> {
        asSelect().count()
    }

    public func count<Filter: SQL.QueryExpression<Bool>>(
        filter: (From.TableColumns) -> Filter
    ) -> SQL.Select<Int, From, ()> {
        asSelect().count(filter: filter)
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
        asSelect().query
    }
}
