public import ISO_9075_2

extension RangeReplaceableCollection {
    public init<each Q: SQL.Query.Expression>(_ elements: repeat each Q)
    where Element == ISO.`9075`.`2`.Fragment {
        self.init([ISO.`9075`.`2`.Fragment].fragments(repeat each elements))
    }

    func removingDuplicates() -> Self where Element: Hashable {
        var set: Set<Element> = []
        return filter { set.insert($0).inserted }
    }
}
