public import SQL
public import SQL_Macros

extension Laws {
    @Table("sql_laws_rows")
    public struct Row: Equatable, Sendable, SQL.Table {
        public let id: Cardinal
        public var name: String

        public init(id: Cardinal, name: String) {
            self.id = id
            self.name = name
        }
    }
}
