public import Lock
public import SQL

extension SQL.Revision {
    public final class Pin: Sendable {
        let kept: Lock<Int?>

        public init() {
            self.kept = Lock(nil)
        }
    }
}

extension SQL.Revision.Pin {
    public var number: Int? { kept.withLock { $0 } }

    @discardableResult
    public func keep(_ number: Int) -> Int {
        kept.withLock { kept in
            if let pinned = kept { return pinned }
            kept = number
            return number
        }
    }
}
