public import ISO_9075_2

extension SQL.Search.Engine {
    public struct Indexing: Sendable {
        let key: ISO.`9075`.`2`.Fragment
        let collation: ISO.`9075`.`2`.Fragment
        let columns: @Sendable (SQL.Search.Index) -> ISO.`9075`.`2`.Fragment
        let stems: @Sendable (SQL.Search.Index) -> [ISO.`9075`.`2`.Fragment]
        let stemmed: @Sendable (SQL.Search.Index, SQL.Search.Field, String) -> ISO.`9075`.`2`.Fragment

        public init(
            key: ISO.`9075`.`2`.Fragment,
            collation: ISO.`9075`.`2`.Fragment,
            columns: @escaping @Sendable (SQL.Search.Index) -> ISO.`9075`.`2`.Fragment,
            stems: @escaping @Sendable (SQL.Search.Index) -> [ISO.`9075`.`2`.Fragment],
            stemmed: @escaping @Sendable (SQL.Search.Index, SQL.Search.Field, String) -> ISO.`9075`.`2`.Fragment
        ) {
            self.key = key
            self.collation = collation
            self.columns = columns
            self.stems = stems
            self.stemmed = stemmed
        }
    }
}
