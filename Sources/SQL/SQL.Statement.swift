public import Cardinal
public import ISO_9075_2
public import ISO_9075_3

extension SQL {
    public protocol Statement<QueryValue>: SQL.Query.Expression {
        associatedtype From

        associatedtype Joins = ()

        var query: ISO.`9075`.`2`.Fragment { get }

        var _hasUpsertParsingAmbiguity: Bool { get }

        func query(maximum bound: Cardinal) -> ISO.`9075`.`2`.Fragment
    }
}

extension SQL.Statement {
    public var _hasUpsertParsingAmbiguity: Bool { false }

    public var fragment: ISO.`9075`.`2`.Fragment {
        query.parenthesized()
    }
}

extension SQL.Statement {
    @inlinable
    public func execute(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) where QueryValue == () {
        _ = try connection.execute(query)
    }

    @inlinable
    public func changed(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) -> Cardinal where QueryValue == () {
        try connection.execute(query)
    }

    @inlinable
    public func execute<Failure: SQL.Failure>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        as _: Failure.Type
    ) throws(Failure) where QueryValue == () {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in try execute(connection) }
    }

    @inlinable
    public func changed<Failure: SQL.Failure>(
        _ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        as _: Failure.Type
    ) throws(Failure) -> Cardinal where QueryValue == () {
        try Failure.database { () throws(ISO.`9075`.`3`.Error) in try changed(connection) }
    }

    @inlinable
    public var fetch: SQL.Fetching<Self, ISO.`9075`.`3`.Error> { SQL.Fetching(self) }

    @inlinable
    public func fetching<Failure: SQL.Failure>(as _: Failure.Type) -> SQL.Fetching<Self, Failure> { SQL.Fetching(self) }
}

extension SQL.Statement {
    public func query(maximum _: Cardinal) -> ISO.`9075`.`2`.Fragment { query }
}

extension Swift.Sequence where Element: SQL.Statement, Element.QueryValue == () {
    @inlinable
    public func execute(_ connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.`3`.Error) {
        for statement in self { try statement.execute(connection) }
    }
}
