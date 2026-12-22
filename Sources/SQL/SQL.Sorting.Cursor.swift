extension SQL.Sorting {
    public struct Cursor {
        public let keys: (repeat each Key)
        public let primary: Record.PrimaryKey

        public init(_ keys: repeat each Key, primary: Record.PrimaryKey) {
            self.keys = (repeat each keys)
            self.primary = primary
        }
    }
}

extension SQL.Sorting.Cursor: Equatable where Record.PrimaryKey: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        for (left, right) in repeat (each lhs.keys, each rhs.keys) {
            guard equal(left, right) else { return false }
        }
        return equal(lhs.primary, rhs.primary)
    }
}

private func equal<Value: Equatable>(_ left: Value, _ right: Value) -> Bool { left == right }

extension SQL.Sorting.Cursor: Sendable where repeat each Key: Sendable, Record.PrimaryKey: Sendable {}
