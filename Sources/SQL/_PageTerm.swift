internal import ISO_9075_2
internal import Order

struct _PageTerm {
    let operand: ISO.`9075`.`2`.Fragment
    let selected: ISO.`9075`.`2`.Fragment
    let direction: Order.Direction
    let nulls: SQL.Nulls?
}

extension _PageTerm {
    init<Value>(_ term: _OrderingTerm<Value>, selected: _OrderingTerm<Value>) {
        self.init(
            operand: term.operand,
            selected: selected.operand,
            direction: term.direction,
            nulls: term.nulls ?? (Value.self is any _OptionalProtocol.Type ? term.direction.nulls : nil)
        )
    }

    var ordering: ISO.`9075`.`2`.Fragment {
        SQL.Expression(operand, as: Swift.Int.self).ordered(direction, nulls: nulls).fragment
    }

    func passed(_ last: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        guard !last.isNull else { return nulls == .first ? "(\(operand)) IS NOT NULL" : "1 = 0" }
        return orNull("(\(operand)) \(direction.beyond) (\(last))")
    }

    func reached(_ last: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        guard !last.isNull else { return nulls == .first ? "1 = 1" : "(\(operand)) IS NULL" }
        return orNull("(\(operand)) \(direction.beyond)= (\(last))")
    }

    private func orNull(_ condition: ISO.`9075`.`2`.Fragment) -> ISO.`9075`.`2`.Fragment {
        nulls == .last ? "(\(condition)) OR ((\(operand)) IS NULL)" : condition
    }
}

extension [_PageTerm] {
    init<each Value: SQL.Query.Bindable>(_ order: () -> (repeat _OrderingTerm<each Value>)) {
        let terms = order()
        let selected = $_isSelecting.withValue(true) { order() }
        self = []
        for (term, selected) in repeat (each terms, each selected) {
            append(_PageTerm(term, selected: selected))
        }
    }

    init<From: SQL.Keyed.Table>(key _: From.Type, _ direction: Order.Direction) {
        let columns = From.columns.primaryKey._names.compactMap { name in From.Definition.all.first { $0.name == name } }
        let selected = $_isSelecting.withValue(true) { columns.map(\.fragment) }
        self = zip(columns, selected).map { column, selected in
            _PageTerm(operand: column.fragment, selected: selected, direction: direction, nulls: nil)
        }
    }

    func condition<each Value: SQL.Query.Representable & SQL.Query.Expression>(
        after last: (repeat (each Value).QueryOutput)?,
        as _: (repeat each Value).Type
    ) -> ISO.`9075`.`2`.Fragment? {
        guard let last else { return nil }
        var values: [ISO.`9075`.`2`.Fragment] = []
        for (type, output) in repeat ((each Value).self, each last) {
            values.append(contentsOf: type.init(output: output)._allFragments)
        }
        return condition(after: values)
    }

    func condition(after values: [ISO.`9075`.`2`.Fragment]) -> ISO.`9075`.`2`.Fragment? {
        var condition: ISO.`9075`.`2`.Fragment?
        for (term, value) in zip(self, values).reversed() {
            condition = condition.map { "(\(term.reached(value))) AND ((\(term.passed(value))) OR (\($0)))" } ?? term.passed(value)
        }
        return condition
    }
}

extension ISO.`9075`.`2`.Fragment {
    fileprivate var isNull: Swift.Bool {
        self == "NULL" || self == "\(ISO.`9075`.`2`.Value.null)"
    }
}

extension Order.Direction {
    fileprivate var beyond: ISO.`9075`.`2`.Fragment {
        switch self {
        case .ascending: ">"
        case .descending: "<"
        }
    }

    fileprivate var nulls: SQL.Nulls {
        switch self {
        case .ascending: .last
        case .descending: .first
        }
    }
}
