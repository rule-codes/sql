import ISO_9075

extension SQL {
    public protocol Draft: SQL.Table {
        associatedtype SourceTable: SQL.Table where SourceTable.Draft == Self

        init(_ source: SourceTable)
    }
}
