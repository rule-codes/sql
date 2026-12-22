public enum Census {}
public enum Git {}

extension Census {
    public enum Repository {
        public struct ID: Hashable, Sendable {
            public let underlying: String
            public init(_ underlying: String) { self.underlying = underlying }
        }
    }
}

extension Git {
    public struct Commit: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init?(rawValue: String) {
            guard rawValue.utf8.count == 40, rawValue.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }) else { return nil }
            self.rawValue = rawValue
        }
    }
}
