import ISO_9075

struct _CasePayload<QueryValue: SQL.Table>: SQL.Query.Expression {
    let _allFragments: [ISO.`9075`.Fragment]
}

extension _CasePayload {
    var fragment: ISO.`9075`.Fragment { _allFragments.joined(separator: ", ") }
}
