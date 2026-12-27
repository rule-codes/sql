public import Cardinal
public import ISO_9075_3

extension ISO.`9075`.`3`.Connection where Self: ~Copyable, Self: ~Escapable {
    @inlinable
    func fetchAll<Value>(
        _ statement: ISO.`9075`.`2`.Fragment,
        decoding: (inout SQL.Query.Decoding.Row<Row>) throws(SQL.Query.Decoding.Error) -> Value
    ) throws(ISO.`9075`.`3`.Error) -> [Value] {
        try fetchAll(statement) { row throws(ISO.`9075`.`3`.Error) in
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
        _ statement: ISO.`9075`.`2`.Fragment,
        decoding: (inout SQL.Query.Decoding.Row<Row>) throws(SQL.Query.Decoding.Error) -> Value
    ) throws(ISO.`9075`.`3`.Error) -> Value? {
        try fetchOne(statement) { row throws(ISO.`9075`.`3`.Error) in
            var decoder = SQL.Query.Decoding.Row(row: row)
            do throws(SQL.Query.Decoding.Error) {
                return try decoding(&decoder)
            } catch {
                throw .decoding("\(error)")
            }
        }
    }

    @inlinable
    func fetchAll<Value>(
        _ statement: ISO.`9075`.`2`.Fragment,
        maximum bound: Cardinal,
        decoding: (inout SQL.Query.Decoding.Row<Row>) throws(SQL.Query.Decoding.Error) -> Value
    ) throws(ISO.`9075`.`3`.Error) -> [Value] {
        var decoded: Cardinal = 0
        return try fetchAll(statement) { row throws(ISO.`9075`.`3`.Error) in
            guard decoded < bound else {
                throw .diagnostic(
                    ISO.`9075`.`3`.Diagnostic(
                        state: .cardinalityViolation,
                        message: "the statement returned more than its bound of \(bound) rows"
                    )
                )
            }
            decoded = decoded.add.saturating(1)
            var decoder = SQL.Query.Decoding.Row(row: row)
            do throws(SQL.Query.Decoding.Error) {
                return try decoding(&decoder)
            } catch {
                throw .decoding("\(error)")
            }
        }
    }

    @inlinable
    func fetchEach<Value, Thrown: Swift::Error>(
        _ statement: ISO.`9075`.`2`.Fragment,
        decoding: (inout SQL.Query.Decoding.Row<Row>) throws(SQL.Query.Decoding.Error) -> Value,
        body: (Value) throws(Thrown) -> ISO.`9075`.`3`.Iteration
    ) throws(ISO.`9075`.`3`.Failure<Thrown>) {
        try fetchEach(
            statement,
            decode: { row throws(ISO.`9075`.`3`.Error) in
                var decoder = SQL.Query.Decoding.Row(row: row)
                do throws(SQL.Query.Decoding.Error) {
                    return try decoding(&decoder)
                } catch {
                    throw .decoding("\(error)")
                }
            },
            body: body
        )
    }
}
