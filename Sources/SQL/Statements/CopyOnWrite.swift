import Ownership

@propertyWrapper
package struct CopyOnWrite<Value> {
    var box: Ownership.Box<Value>
    package init(wrappedValue: Value) {
        self.box = Ownership.Box(wrappedValue)
    }

    package var wrappedValue: Value {
        _read { yield box.value }
        _modify { yield &box.value }
    }
}

extension CopyOnWrite: Sendable where Value: Sendable {}
