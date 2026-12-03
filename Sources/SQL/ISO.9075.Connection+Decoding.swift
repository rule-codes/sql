public import ISO_9075_Call_Level_Interface

extension ISO.`9075`.Connection where Self: ~Copyable, Self: ~Escapable {
    @inlinable
    @usableFromInline
    func fetchAll<Value>(
        _ statement: ISO.`9075`.Fragment,
        decoding: (inout SQL.QueryRowDecoder<Row>) throws(SQL.QueryDecodingError) -> Value
    ) throws(ISO.`9075`.Error) -> [Value] {
        try fetchAll(statement) { row throws(ISO.`9075`.Error) in
            var decoder = SQL.QueryRowDecoder(row: row)
            do throws(SQL.QueryDecodingError) {
                return try decoding(&decoder)
            } catch {
                throw .decoding("\(error)")
            }
        }
    }
}
