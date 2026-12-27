func _selecting<Value>(_ body: () -> Value) -> Value {
    $_isSelecting.withValue(true, operation: body)
}
