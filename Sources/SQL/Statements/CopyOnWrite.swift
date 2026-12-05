@propertyWrapper
package struct CopyOnWrite<Value> {
    var storage: Storage
    package init(wrappedValue: Value) {
        self.storage = Storage(value: wrappedValue)
    }

    /// A property wrapper's `wrappedValue` has to be declared in its body.
    package var wrappedValue: Value {
        get { storage.value }
        set {
            if isKnownUniquelyReferenced(&storage) {
                storage.value = newValue
            } else {
                storage = Storage(value: newValue)
            }
        }
    }
}

extension CopyOnWrite: Sendable where Value: Sendable {}
