import Ownership

@propertyWrapper
package struct CopyOnWrite<Value> {
    var box: Ownership.Box<Value>
    package init(wrappedValue: Value) {
        self.box = Ownership.Box(wrappedValue)
    }

    package var wrappedValue: Value {
        get { box.value }
        set { box.value = newValue }
    }
}

extension CopyOnWrite: Sendable where Value: Sendable {}
