extension KeyPath where Root: SQL.Table {
    func joined(to column: PartialKeyPath<Value>) -> PartialKeyPath<Root>? {
        #if hasFeature(Embedded)
            \Root.[at: self, column: column]
        #else
            (self as PartialKeyPath).appending(path: column)
        #endif
    }

    func through<Member>(_ member: KeyPath<Value, Member>) -> KeyPath<Root, Member> {
        #if hasFeature(Embedded)
            \Root.[at: self, column: member]
        #else
            appending(path: member)
        #endif
    }
}
