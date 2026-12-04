import ISO_9075_Foundation

extension SQL.Columns {
    public enum Storage {
        case virtual, stored
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Columns.Storage")
    public typealias GeneratedColumnStorage = SQL.Columns.Storage
}
