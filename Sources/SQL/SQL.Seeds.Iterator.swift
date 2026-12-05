import ISO_9075_Foundation

extension SQL.Seeds {
    public struct Iterator: IteratorProtocol {
        var seeds: ArraySlice<SQL.Seed>
    }
}

extension SQL.Seeds.Iterator {
    public mutating func next() -> SQL.Expression<Void>? {
        guard let first = seeds.first else { return nil }
        let batch = seeds.prefix { $0.table == first.table }
        seeds.removeFirst(batch.count)
        return first.insert(batch.map(\.row))
    }
}
