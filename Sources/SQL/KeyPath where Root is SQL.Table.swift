extension KeyPath where Root: SQL.Table {
    func joined(to column: PartialKeyPath<Value>) -> PartialKeyPath<Root>? {
        #if hasFeature(Embedded)
            \Root.[at: self, column: column]
        #else
            (self as PartialKeyPath).appending(path: column)
        #endif
    }
}

#if hasFeature(Embedded)
    extension KeyPath where Root: SQL.Table {
        func appending<Member>(path: KeyPath<Value, Member>) -> KeyPath<Root, Member> {
            \Root.[at: self, column: path]
        }
    }
#endif
