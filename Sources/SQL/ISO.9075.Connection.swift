public import ISO_9075_Call_Level_Interface

extension ISO.`9075`.Connection where Self: ~Copyable, Self: ~Escapable {
    @inlinable
    func fetchAll<Value>(
        _ statement: ISO.`9075`.Fragment,
        decoding: (inout SQL.Query.Decoding.Row<Row>) throws(SQL.Query.Decoding.Error) -> Value
    ) throws(ISO.`9075`.Error) -> [Value] {
        try fetchAll(statement) { row throws(ISO.`9075`.Error) in
            var decoder = SQL.Query.Decoding.Row(row: row)
            do throws(SQL.Query.Decoding.Error) {
                return try decoding(&decoder)
            } catch {
                throw .decoding("\(error)")
            }
        }
    }

    @inlinable
    func fetchOne<Value>(
        _ statement: ISO.`9075`.Fragment,
        decoding: (inout SQL.Query.Decoding.Row<Row>) throws(SQL.Query.Decoding.Error) -> Value
    ) throws(ISO.`9075`.Error) -> Value? {
        try fetchOne(statement) { row throws(ISO.`9075`.Error) in
            var decoder = SQL.Query.Decoding.Row(row: row)
            do throws(SQL.Query.Decoding.Error) {
                return try decoding(&decoder)
            } catch {
                throw .decoding("\(error)")
            }
        }
    }
}
