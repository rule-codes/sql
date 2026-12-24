public import ISO_9075_2

public struct _SelectClauses: Sendable {
    var isEmpty = false
    var distinct = false
    var columns: [ISO.`9075`.`2`.Fragment] = []
    var from: ISO.`9075`.`2`.Fragment?
    var joins: [_JoinClause] = []
    var `where`: [ISO.`9075`.`2`.Fragment] = []
    var group: [ISO.`9075`.`2`.Fragment] = []
    var having: [ISO.`9075`.`2`.Fragment] = []
    var window: [ISO.`9075`.`2`.Fragment] = []
    var order: [ISO.`9075`.`2`.Fragment] = []
    var limit: _LimitClause?
    var valuesElements: [SQL.Layout] = []
}

extension _SelectClauses {
    func aliasing<T: SQL.Table, Name: SQL.Alias>(
        _ table: T.Type,
        as alias: Name.Type
    ) -> Self {
        var clauses = self
        clauses.columns = columns.map { $0.aliasing(table, as: alias) }
        clauses.from = from.map { $0.aliasing(table, as: alias) }
        clauses.joins = joins.map { $0.aliasing(table, as: alias) }
        clauses.where = `where`.map { $0.aliasing(table, as: alias) }
        clauses.group = group.map { $0.aliasing(table, as: alias) }
        clauses.having = having.map { $0.aliasing(table, as: alias) }
        clauses.order = order.map { $0.aliasing(table, as: alias) }
        clauses.limit = limit.map { $0.aliasing(table, as: alias) }
        return clauses
    }
}
