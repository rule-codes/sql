import ISO_9075_Foundation

extension SQL {
    public protocol Draft: SQL.Table {
        associatedtype SourceTable: SQL.Table where SourceTable.Draft == Self

        init(_ source: SourceTable)
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Draft")
    public typealias TableDraft = SQL.Draft
}
