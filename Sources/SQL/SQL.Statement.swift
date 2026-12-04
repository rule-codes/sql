public import ISO_9075_Foundation

extension SQL {
    public protocol Statement<QueryValue>: SQL.Query.Expression {
        associatedtype From

        associatedtype Joins = ()

        var query: ISO.`9075`.Fragment { get }

        var _hasUpsertParsingAmbiguity: Bool { get }
    }
}

extension SQL.Statement {
    public var _hasUpsertParsingAmbiguity: Bool { false }

    public var queryFragment: ISO.`9075`.Fragment {
        "(\(.newline)\(query.indented())\(.newline))"
    }
}
