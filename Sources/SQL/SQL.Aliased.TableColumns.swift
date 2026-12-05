import ISO_9075_Foundation
import Standard_Library_Extensions

extension SQL.Aliased where Base: SQL.Table {
    @dynamicMemberLookup
    public struct TableColumns: Sendable, SQL.Definition {}
}

extension SQL.Aliased.TableColumns {
    public typealias QueryValue = SQL.Aliased<Base, Name>

    public static var all: [SQL.Column<SQL.Aliased<Base, Name>>] {
        Base.TableColumns.all.map { $0.aliased(Name.self) }
    }

    public static var writable: [SQL.Column<SQL.Aliased<Base, Name>>] {
        Base.TableColumns.writable.map { $0.aliased(Name.self) }
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Stored<Base, Member>>
    ) -> SQL.Columns.Stored<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Stored<SQL.Aliased<Base, Name>, Member>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Generated<Base, Member>>
    ) -> SQL.Columns.Generated<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Generated<SQL.Aliased<Base, Name>, Member>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Group<Base, Member>>
    ) -> SQL.Columns.Group<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Group<SQL.Aliased<Base, Name>, Member>(
            column.groupName,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.Columns.Nullable<Base, Member>>
    ) -> SQL.Columns.Nullable<SQL.Aliased<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.Columns.Nullable(
            base: SQL.Columns.Group<SQL.Aliased<Base, Name>, Member?>(
                column.groupName,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        )
    }
}

extension SQL.Aliased.TableColumns: SQL.Keyed.Definition
where Base.TableColumns: SQL.Keyed.Definition {
    public typealias PrimaryKey = Base.PrimaryKey

    public var primaryKey: SQL.Aliased<Base, Name>.PrimaryColumn {
        SQL.Aliased<Base, Name>.PrimaryColumn()
    }
}
