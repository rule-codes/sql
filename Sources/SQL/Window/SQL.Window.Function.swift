public import ISO_9075_2

extension SQL.Window {
    public struct Function<QueryValue> {
        let call: ISO.`9075`.`2`.Fragment
        let window: Over

        init(_ name: String, _ arguments: [ISO.`9075`.`2`.Fragment] = []) {
            var call = ISO.`9075`.`2`.Fragment()
            call.segments.reserveCapacity(arguments.reduce(2) { $0 + $1.segments.count + 1 })
            call.append(sql: name + "(")
            call.append(arguments, separator: ", ")
            call.append(sql: ")")
            self.init(call: call)
        }

        init(call: ISO.`9075`.`2`.Fragment, window: Over = .specification(ISO.`9075`.`2`.Fragment())) {
            self.call = call
            self.window = window
        }

        public init(aggregate: some SQL.Query.Expression<QueryValue>) {
            self.init(call: aggregate.fragment)
        }
    }
}

extension SQL.Window.Function: Sendable {}

extension SQL.Window.Function: SQL.Query.Expression {
    public var fragment: ISO.`9075`.`2`.Fragment {
        switch window {
        case .specification(let specification): "\(call) OVER (\(specification))"
        case .name(let name): "\(call) OVER \(quote: name)"
        }
    }
}

extension SQL.Window.Function {
    public func over() -> Self {
        Self(call: call)
    }

    public func over(_ specify: (SQL.Window.Specification) -> SQL.Window.Specification) -> Self {
        Self(call: call, window: .specification(specify(SQL.Window.Specification()).fragment))
    }

    public func over(_ name: String) -> Self {
        Self(call: call, window: .name(name))
    }
}

extension SQL.Select {
    public func window(
        _ name: String,
        _ specify: (SQL.Window.Specification) -> SQL.Window.Specification
    ) -> Self {
        window(name, as: specify(SQL.Window.Specification()).fragment)
    }
}
