import Ownership

@propertyWrapper
package struct CopyOnWrite<Value> {
    var box: Ownership.Box<Value>
    package init(wrappedValue: Value) {
        self.box = Ownership.Box(wrappedValue)
    }

    /// A property wrapper's `wrappedValue` has to be declared in its body.
    package var wrappedValue: Value {
        get { box.value }
        set { box.value = newValue }
    }
}

extension CopyOnWrite: Sendable where Value: Sendable {}
