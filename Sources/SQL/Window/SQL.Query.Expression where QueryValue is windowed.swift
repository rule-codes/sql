public import Cardinal
internal import ISO_9075_2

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

    public func firstValue() -> SQL.Window.Function<QueryValue> {
        SQL.Window.Function("first_value", [fragment])
    }

    public func lastValue() -> SQL.Window.Function<QueryValue> {
        SQL.Window.Function("last_value", [fragment])
    }

    public func nthValue(_ position: Cardinal) -> SQL.Window.Function<QueryValue._Optionalized> {
        precondition(position > 0, "nth_value position must be positive (1-indexed)")
        return SQL.Window.Function("nth_value", [fragment, "\(raw: position.description)"])
    }

    private func shifted(by offset: Cardinal, default defaultValue: QueryValue?) -> [ISO.`9075`.`2`.Fragment] {
        [fragment, "\(raw: offset.description)"] + (defaultValue.map { [$0.fragment] } ?? [])
    }
}
