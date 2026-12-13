import ISO_9075

extension SQL.Columns {
    public protocol Writable<Root, Value>: SQL.Columns.Expression {}
}
