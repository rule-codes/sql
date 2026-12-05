import ISO_9075_Foundation

extension SQL {
    public struct Seeds: Swift.Sequence {
        let seeds: [SQL.Seed]

        public init(@SQL.Seeds.Builder _ build: () -> [SQL.Seed]) {
            self.seeds = build()
        }
    }
}

extension SQL.Seeds {
    public func makeIterator() -> Iterator {
        Iterator(seeds: seeds[...])
    }
}
