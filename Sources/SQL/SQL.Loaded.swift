#if !hasFeature(Embedded)
    public import ISO_9075_3

    extension SQL {
        public struct Loaded<Record: SQL.Table, Value, each Property> where Record.QueryOutput == Record {
            let make: (repeat each Property) -> Value
            let parts: (repeat any SQL.Loading<Record, each Property>)

            public init(
                _ make: @escaping (repeat each Property) -> Value,
                _ parts: repeat any SQL.Loading<Record, each Property>
            ) {
                self.make = make
                self.parts = (repeat each parts)
            }
        }
    }

    extension SQL.Loaded: SQL.Loading {
        public func values(
            of records: [Record],
            from query: SQL.SelectOf<Record>,
            _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
        ) throws(ISO.`9075`.`3`.Error) -> [Value] {
            let columns = (repeat try Part(loading: each parts).column(of: records, from: query, connection))
            return records.indices.map { index in make(repeat (each columns)[index]) }
        }
    }

    private struct Part<Record: SQL.Table, Value> where Record.QueryOutput == Record {
        let loading: any SQL.Loading<Record, Value>
    }

    extension Part {
        func column(
            of records: [Record],
            from query: SQL.SelectOf<Record>,
            _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
        ) throws(ISO.`9075`.`3`.Error) -> [Value] {
            let values = try loading.values(of: records, from: query, connection)
            guard values.count == records.count else { throw .decoding("\(values.count) values for \(records.count) rows of \(Record.primary.name)") }
            return values
        }
    }
#endif
