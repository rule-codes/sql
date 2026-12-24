import ISO_9075_2

extension SQL.Columns {
    public protocol Writable<Root, Value>: SQL.Columns.Expression {}
}
