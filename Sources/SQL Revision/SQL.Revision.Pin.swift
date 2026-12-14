public import Cardinal
public import SQL
internal import Synchronization

extension SQL.Revision {
    public final class Pin: Sendable {
        let kept: Atomic<Cardinal>

        public init() {
            self.kept = Atomic(Cardinal.max)
        }
    }
}

extension SQL.Revision.Pin {
    public var number: Cardinal? {
        let number = kept.load(ordering: .acquiring)
        return number == .max ? nil : number
    }

    @discardableResult
    public func keep(_ number: Cardinal) -> Cardinal {
        let (exchanged, original) = kept.compareExchange(
            expected: .max,
            desired: number,
            ordering: .acquiringAndReleasing
        )
        return exchanged ? number : original
    }
}
