extension SQL.Search {
    public struct Key: RawRepresentable, Sendable, Hashable, Comparable, ExpressibleByIntegerLiteral {
        public let rawValue: Swift.Int

        public init(rawValue: Swift.Int) {
            self.rawValue = rawValue
        }

        public init(integerLiteral value: Swift.Int) {
            self.rawValue = value
        }
    }
}

extension SQL.Search.Key {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension SQL.Search.Key: LosslessStringConvertible {
    public var description: Swift.String {
        "\(rawValue)"
    }

    public init?(_ description: Swift.String) {
        guard let value = Swift.Int(description) else { return nil }
        self.init(rawValue: value)
    }
}

extension Swift.Int {
    public init(_ key: SQL.Search.Key) {
        self = key.rawValue
    }
}
