import ISO_9075_2
import Standard_Library_Extensions

extension SQL.Aliased where Base: SQL.Table {
    @dynamicMemberLookup
    public struct Definition: Sendable, SQL.Definition {}
}

extension SQL.Aliased.Definition {
    public typealias QueryValue = SQL.Aliased<Base, Name>

    public static var all: [SQL.Column<SQL.Aliased<Base, Name>>] {
        Base.Definition.all.map { $0.aliased(Name.self) }
    }

    public static var writable: [SQL.Column<SQL.Aliased<Base, Name>>] {
        Base.Definition.writable.map { $0.aliased(Name.self) }
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Stored<Base, Member>>
    ) -> SQL.Columns.Stored<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Stored<SQL.Aliased<Base, Name>, Member>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Generated<Base, Member>>
    ) -> SQL.Columns.Generated<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Generated<SQL.Aliased<Base, Name>, Member>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Group<Base, Member>>
    ) -> SQL.Columns.Group<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Group<SQL.Aliased<Base, Name>, Member>(
            column.field,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.Definition, SQL.Columns.Nullable<Base, Member>>
    ) -> SQL.Columns.Nullable<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Nullable(
            base: SQL.Columns.Group<SQL.Aliased<Base, Name>, Member?>(
                column.field,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        )
    }
}

extension SQL.Aliased.Definition: SQL.Keyed.Definition
where Base.Definition: SQL.Keyed.Definition {
    public typealias PrimaryKey = Base.PrimaryKey

    public var primaryKey: SQL.Aliased<Base, Name>.Primary {
        SQL.Aliased<Base, Name>.Primary()
    }
}

extension SQL.Aliased.Definition: Swift.Equatable where Base: Swift.Equatable, Name: Swift.Equatable {}
extension SQL.Aliased.Definition: Swift.Hashable where Base: Swift.Hashable, Name: Swift.Hashable {}
