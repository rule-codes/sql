import Byte
import ISO_9075_2

extension Optional where Wrapped: SQL.Table {
    @dynamicMemberLookup
    public struct Definition: SQL.Definition {}
}

extension Optional.Definition {
    public typealias QueryValue = Optional

    public static var all: [SQL.Column<Optional>] {
        Wrapped.Definition.all.map { $0.optional }
    }

    public static var writable: [SQL.Column<Optional>] {
        Wrapped.Definition.writable.map { $0.optional }
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Wrapped.Definition, SQL.Columns.Stored<Wrapped, Member>>
    ) -> SQL.Columns.Stored<Optional, Member?> {
        let column = Wrapped.columns[keyPath: keyPath]
        return SQL.Columns.Stored<Optional, Member?>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Wrapped.Definition, SQL.Columns.Generated<Wrapped, Member>>
    ) -> SQL.Columns.Generated<Optional, Member?> {
        let column = Wrapped.columns[keyPath: keyPath]
        return SQL.Columns.Generated<Optional, Member?>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Wrapped.Definition, SQL.Columns.Group<Wrapped, Member>>
    ) -> SQL.Columns.Nullable<Optional, Member> {
        let column = Wrapped.columns[keyPath: keyPath]
        return SQL.Columns.Nullable(
            base: SQL.Columns.Group<Optional, Member?>(
                column.field,
                keyPath: \.[member: \Member.self, column: column.keyPath]
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Wrapped.Definition, SQL.Columns.Nullable<Wrapped, Member>
        >
    ) -> SQL.Columns.Nullable<Optional, Member> {
        let column = Wrapped.columns[keyPath: keyPath]
        return SQL.Columns.Nullable(
            base: SQL.Columns.Group<Optional, Member?>(
                column.field,
                keyPath: \.[flattenedMember: \Member.self, column: column.keyPath]
            )
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Wrapped.Definition, SQL.Columns.Case<Wrapped, Member>>
    ) -> SQL.Columns.Stored<Optional, Member??> {
        let column = Wrapped.columns[keyPath: keyPath].base
        return SQL.Columns.Stored<Optional, Member??>(
            column.name,
            keyPath: \.[member: \Member?.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<
            Wrapped.Definition, SQL.Columns.Variant<Wrapped, Member>
        >
    ) -> SQL.Columns.Group<Optional, Member??> {
        let column = Wrapped.columns[keyPath: keyPath].base
        return SQL.Columns.Group<Optional, Member??>(
            column.field,
            keyPath: \.[member: \Member?.self, column: column.keyPath]
        )
    }

    public subscript<Member: SQL.Query.Expression>(
        dynamicMember keyPath: KeyPath<Wrapped.Definition, Member>
    ) -> some SQL.Query.Expression<Member.QueryValue?> {
        Member?.some(Wrapped.columns[keyPath: keyPath])
    }

    @_disfavoredOverload
    public subscript<QueryValue>(
        dynamicMember keyPath: KeyPath<Wrapped.Definition, some SQL.Query.Expression<QueryValue?>>
    ) -> some SQL.Query.Expression<QueryValue?> {
        Wrapped.columns[keyPath: keyPath]
    }
}

extension Optional.Definition: Swift.Sendable {}
extension Optional.Definition: Swift.Equatable {}
extension Optional.Definition: Swift.Hashable {}
