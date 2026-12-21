public import Cardinal
public import ISO_9075
public import ISO_9075_Call_Level_Interface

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

    public var fragment: ISO.`9075`.Fragment {
        "(\(.newline)\(query.indented())\(.newline))"
    }
}

extension SQL.Statement {
    @inlinable
    public func execute(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) where QueryValue == () {
        _ = try connection.execute(query)
    }

    @inlinable
    public func changed(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) -> Cardinal where QueryValue == () {
        try connection.execute(query)
    }

    @inlinable
    public var fetch: SQL.Fetching<Self> { SQL.Fetching(self) }
}

extension SQL.Statement {
    @usableFromInline
    func query(maximum bound: Cardinal) -> ISO.`9075`.Fragment {
        if let compound = self as? any SQL.Bounded { return compound.limited(to: bound) }
        guard let select = self as? any SQL.Query.Select else { return query }
        return select.limited(to: bound)
    }
}
