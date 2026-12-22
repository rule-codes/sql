public import SQL

extension SQL.Columns {
    public enum Storage {
        case virtual, stored
    }
}

extension SQL.Columns.Storage: Swift.Sendable {}
