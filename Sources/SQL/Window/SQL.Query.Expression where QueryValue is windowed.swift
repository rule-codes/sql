public import Cardinal
internal import ISO_9075

extension SQL.Query.Expression where QueryValue: SQL.Query.Bindable {
    public func lag(
        offset: Cardinal = 1,
        default defaultValue: QueryValue? = nil
    ) -> SQL.Window.Function<QueryValue._Optionalized> {
        SQL.Window.Function("lag", shifted(by: offset, default: defaultValue))
    }

    public func lead(
        offset: Cardinal = 1,
        default defaultValue: QueryValue? = nil
    ) -> SQL.Window.Function<QueryValue._Optionalized> {
        SQL.Window.Function("lead", shifted(by: offset, default: defaultValue))
    }

    // swift-linter:disable:next compound identifier
    // REASON: ISO 9075's first_value.
    public func firstValue() -> SQL.Window.Function<QueryValue> {
        SQL.Window.Function("first_value", [queryFragment])
    }

    // swift-linter:disable:next compound identifier
    // REASON: ISO 9075's last_value.
    public func lastValue() -> SQL.Window.Function<QueryValue> {
        SQL.Window.Function("last_value", [queryFragment])
    }

    // swift-linter:disable:next compound identifier
    // REASON: ISO 9075's nth_value.
    public func nthValue(_ position: Cardinal) -> SQL.Window.Function<QueryValue._Optionalized> {
        precondition(position > 0, "nth_value position must be positive (1-indexed)")
        return SQL.Window.Function("nth_value", [queryFragment, "\(raw: position.description)"])
    }

    private func shifted(by offset: Cardinal, default defaultValue: QueryValue?) -> [ISO.`9075`.Fragment] {
        [queryFragment, "\(raw: offset.description)"] + (defaultValue.map { [$0.queryFragment] } ?? [])
    }
}
