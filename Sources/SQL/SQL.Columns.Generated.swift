import ISO_9075_2

extension SQL.Columns {
    public struct Generated<Root: SQL.Table, Value: SQL.Query.Representable & SQL.Query.Bindable>:
        SQL.Columns.Expression
    {
        public let name: String

        @usableFromInline
        let _keyPath: () -> KeyPath<Root, Value.QueryOutput>

        @inlinable
        public init(
            _ name: String,
            keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>
        ) {
            self.name = name
            self._keyPath = keyPath
        }

        @inlinable
        public init(
            _ name: String,
            keyPath: @autoclosure @escaping () -> KeyPath<Root, Value.QueryOutput>
        ) where Value == Value.QueryOutput {
            self.name = name
            self._keyPath = keyPath
        }
    }
}
