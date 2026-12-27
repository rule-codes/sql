import ISO_9075_2

extension [ISO.`9075`.`2`.Fragment] {
    static func returning<From: SQL.Table, each Value: SQL.Query.Representable>(
        _ columns: repeat SQL.Columns.Stored<From, each Value>
    ) -> Self {
        var fragments = Self()
        for column in repeat each columns {
            fragments.append(column.returning)
        }
        return fragments
    }
}
