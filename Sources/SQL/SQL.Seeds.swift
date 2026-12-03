public import ISO_9075_Foundation

extension SQL {
    public struct Seeds: Swift.Sequence {
        let seeds: [SQL.Seed]

        public init(@SQL.SeedsBuilder _ build: () -> [SQL.Seed]) {
            self.seeds = build()
        }

        public struct Iterator: IteratorProtocol {
            var seeds: ArraySlice<SQL.Seed>

            public mutating func next() -> SQL.SQLQueryExpression<Void>? {
                guard let first = seeds.first else { return nil }
                let batch = seeds.prefix { $0.table == first.table }
                seeds.removeFirst(batch.count)
                return first.insert(batch.map(\.row))
            }
        }
    }
}

extension SQL.Seeds {
    public func makeIterator() -> Iterator {
        Iterator(seeds: seeds[...])
    }
}
