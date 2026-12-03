import ISO_9075_Foundation

extension SQL {
    public protocol TableDraft: SQL.Table {
        associatedtype SourceTable: SQL.Table where SourceTable.Draft == Self

        init(_ source: SourceTable)
    }
}
