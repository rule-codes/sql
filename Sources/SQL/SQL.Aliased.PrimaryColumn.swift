public import ISO_9075_Foundation
import Standard_Library_Extensions

extension SQL.Aliased where Base: SQL.Table, Base.TableColumns: SQL.Keyed.Definition {
    public struct PrimaryColumn: _TableColumnExpression {}
}

extension SQL.Aliased.PrimaryColumn {
    public typealias Root = SQL.Aliased<Base, Name>

    public typealias Value = Base.PrimaryKey

    public var _names: [String] {
        Base.columns.primaryKey._names
    }

    public var defaultValue: Base.PrimaryKey.QueryOutput? {
        Base.columns.primaryKey.defaultValue
    }

    public var keyPath: KeyPath<SQL.Aliased<Base, Name>, Base.PrimaryKey.QueryOutput> {
        \.[member: \Base.PrimaryKey.self, column: Base.columns.primaryKey.keyPath]
    }

    public var queryFragment: ISO.`9075`.Fragment {
        Base.columns.primaryKey._names
            .map { "\(SQL.Aliased<Base, Name>.self).\(quote: $0)" }
            .joined(separator: ", ")
    }
}

extension SQL.Aliased.PrimaryColumn: SQL.Columns.Expression
where Base.TableColumns.PrimaryColumn: SQL.Columns.Expression {
    public var name: String {
        Base.columns.primaryKey.name
    }
}

extension SQL.Aliased.PrimaryColumn: SQL.Columns.Writable
where Base.TableColumns.PrimaryColumn: SQL.Columns.Writable {}
