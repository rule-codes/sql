public import ISO_9075_2

extension SQL {
    @dynamicMemberLookup
    public struct Updates<Base: SQL.Table> {
        package var updates: [(String, ISO.`9075`.`2`.Fragment)] = []

        init(_ body: (inout Self) -> Void) {
            body(&self)
        }
    }
}

extension SQL.Updates {
    var isEmpty: Bool {
        updates.isEmpty
    }

    mutating func set(
        _ column: SQL.Column<Base>,
        _ value: ISO.`9075`.`2`.Fragment
    ) {
        updates.append((column.name, value))
    }

    public subscript<Value>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Stored<Base, Value>>
    ) -> any SQL.Query.Expression<Value> {
        get { Base.columns[keyPath: keyPath] }
        set { updates.append((Base.columns[keyPath: keyPath].name, newValue.fragment)) }
    }

    @_disfavoredOverload
    public subscript<Value>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Stored<Base, Value>>
    ) -> SQL.Expression<Value> {
        get { SQL.Expression(Base.columns[keyPath: keyPath]) }
        set { updates.append((Base.columns[keyPath: keyPath].name, newValue.fragment)) }
    }

    @_disfavoredOverload
    @available(
        *,
        unavailable,
        message: """
            Use '#bind' to explicitly wrap this value in a query expression: '$0.column = #bind(value)'
            """
    )
    public subscript<Value: SQL.Query.Expression>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Stored<Base, Value>>
    ) -> Value.QueryOutput {
        get { fatalError("An update only writes this column; it never reads it.") }
        set { _ = newValue }
    }

    public subscript<Value: SQL.Table>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Group<Base, Value>>
    ) -> SQL.Updates<Base>.Group<Value> {
        get { SQL.Updates<Base>.Group(group: Base.columns[keyPath: keyPath]) }
        set { updates.append(contentsOf: newValue.updates) }
    }

    public subscript<Value>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Nullable<Base, Value>>
    ) -> SQL.Updates<Base>.Group<Value?> {
        get { SQL.Updates<Base>.Group<Value?>(group: Base.columns[keyPath: keyPath].base) }
        set { updates.append(contentsOf: newValue.updates) }
    }

    @_disfavoredOverload
    public subscript<Value>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Nullable<Base, Value>>
    ) -> Value.QueryOutput? {
        @available(
            *,
            unavailable,
            message: """
                Use '#bind' to explicitly wrap this value in a query expression: '$0.column = #bind(value)'
                """
        )
        get { fatalError("An update only writes this column; it never reads it.") }
        set {
            let row = Value?(output: newValue)
            updates.append(
                contentsOf: Value?.Definition.writable.map { ($0.name, $0.render(row)) }
            )
        }
    }

    @_disfavoredOverload
    public subscript<Value: SQL.Query.Expression>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Group<Base, Value>>
    ) -> Value.QueryOutput {
        @available(
            *,
            unavailable,
            message: """
                Use '#bind' to explicitly wrap this value in a query expression: '$0.column = #bind(value)'
                """
        )
        get { fatalError("An update only writes this column; it never reads it.") }
        set {
            let row = Value(output: newValue)
            updates.append(
                contentsOf: Value.Definition.writable.map { ($0.name, $0.render(row)) }
            )
        }
    }
}

extension SQL.Updates: SQL.Query.Expression {
    public typealias QueryValue = Never

    public var fragment: ISO.`9075`.`2`.Fragment {
        var assignments = ISO.`9075`.`2`.Fragment()
        assignments.append(sql: "SET ")
        for (index, (name, value)) in updates.enumerated() {
            if index > 0 { assignments.append(sql: ", ") }
            assignments.append(quote: name)
            assignments.append(sql: " = ")
            assignments.append(value)
        }
        return assignments
    }
}

extension SQL.Updates: Swift.Sendable where Base: Swift.Sendable {}
