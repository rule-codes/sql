public import SQL
import SQL_Mapping

extension SQL {
    public struct Partial<Record: SQL.Table> {
        private var cells: [PartialKeyPath<Record>: Any] = [:]

        public init() {}

        public subscript<Column>(_ column: KeyPath<Record, Column>) -> Column {
            get throws(SQL.Unreadable) {
                guard let cell = cells[column] as? Column else { throw .init(column, "nothing") }
                return cell
            }
        }

        public mutating func set<Column>(_ column: KeyPath<Record, Column>, to cell: Column) { cells[column] = cell }
    }
}
