internal import ISO_9075
internal import ISO_9075_Call_Level_Interface

extension SQL.Select where From: SQL.Table {
    func paged(by terms: [_PageTerm], from condition: ISO.`9075`.Fragment?) throws(ISO.`9075`.Error) -> Self {
        guard clauses.order.isEmpty, clauses.limit == nil else {
            throw .binding(ISO.`9075`.Value.Failure("a page writes the order and the bound of its statement, which has one of its own"))
        }
        var select = self
        select.clauses.order = terms.map(\.ordering)
        guard let condition else { return select }
        if clauses.group.isEmpty {
            select.clauses.where.append(condition)
        } else {
            select.clauses.having.append(condition)
        }
        return select
    }

    func selecting(_ terms: [_PageTerm]) -> Self {
        var select = self
        if select.clauses.columns.isEmpty {
            select.clauses.columns =
                ([$_isSelecting.withValue(true) { From._fromTable?.columns }] + clauses.joins.map(\.tableColumns)).compactMap(\.self)
        }
        select.clauses.columns.append(contentsOf: terms.map(\.selected))
        return select
    }
}
