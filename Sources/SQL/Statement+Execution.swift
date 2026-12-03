public import Cardinal
public import ISO_9075_Call_Level_Interface

extension SQL.Statement {
    @inlinable
    public func execute(_ connection: borrowing some ISO.`9075`.Connection & ~Copyable & ~Escapable) throws(ISO.`9075`.Error) where QueryValue == () {
        _ = try connection.execute(query)
    }

    @inlinable
    public var fetch: SQL.Fetching<Self> { SQL.Fetching(self) }
}

extension SQL.Table {
    @inlinable
    public static var fetch: SQL.Fetching<DefaultScope> { all.fetch }
}
