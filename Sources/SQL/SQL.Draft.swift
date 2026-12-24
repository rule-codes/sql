import ISO_9075_2

extension SQL {
    public protocol Draft: SQL.Table {
        associatedtype SourceTable: SQL.Table where SourceTable.Draft == Self

        init(_ source: SourceTable)
    }
}
