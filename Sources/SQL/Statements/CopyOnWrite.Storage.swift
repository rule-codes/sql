extension CopyOnWrite {
    final class Storage {
        var value: Value
        init(value: Value) {
            self.value = value
        }
    }
}

// swift-linter:disable:next unchecked sendable without reason
// REASON: copy on write: the storage is written only after isKnownUniquelyReferenced, so a shared
// instance is only read.
extension CopyOnWrite.Storage: @unchecked Sendable where Value: Sendable {}
