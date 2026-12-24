import ISO_9075_2

struct _CasePayload<QueryValue: SQL.Table>: SQL.Query.Expression {
    let _allFragments: [ISO.`9075`.`2`.Fragment]
}

extension _CasePayload {
    var fragment: ISO.`9075`.`2`.Fragment { _allFragments.joined(separator: ", ") }
}
