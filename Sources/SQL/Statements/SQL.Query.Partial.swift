extension SQL.Query {
    public protocol Partial<QueryValue>: SQL.Statement {}
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Query.Partial")
    public typealias PartialSelectStatement = SQL.Query.Partial
}
