public import ISO_9075_2
import Standard_Library_Extensions

extension SQL.Aliased where Base: SQL.Table, Base.Definition: SQL.Keyed.Definition {
    public struct Primary: _TableColumnExpression {}
}

extension SQL.Aliased.Primary {
    public typealias Root = SQL.Aliased<Base, Name>

    public typealias Value = Base.PrimaryKey

    public var _names: [String] {
        Base.columns.primaryKey._names
    }

    public var keyPath: KeyPath<SQL.Aliased<Base, Name>, Base.PrimaryKey.QueryOutput> {
        \.[member: \Base.PrimaryKey.self, column: Base.columns.primaryKey.keyPath]
    }

    public var fragment: ISO.`9075`.`2`.Fragment {
        Base.columns.primaryKey._names
            .map { "\(SQL.Aliased<Base, Name>.self).\(quote: $0)" }
            .joined(separator: ", ")
    }
}

extension SQL.Aliased.Primary: SQL.Columns.Expression
where Base.Definition.Primary: SQL.Columns.Expression {
    public var name: String {
        Base.columns.primaryKey.name
    }
}

extension SQL.Aliased.Primary: SQL.Columns.Writable
where Base.Definition.Primary: SQL.Columns.Writable {}

extension SQL.Aliased.Primary: Swift.Sendable where Base: Swift.Sendable, Name: Swift.Sendable {}
extension SQL.Aliased.Primary: Swift.Equatable where Base: Swift.Equatable, Name: Swift.Equatable {}
extension SQL.Aliased.Primary: Swift.Hashable where Base: Swift.Hashable, Name: Swift.Hashable {}
