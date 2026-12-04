import Byte
import ISO_9075_Foundation

extension Optional where Wrapped: SQL.Table {
    @dynamicMemberLookup
    public struct TableColumns: SQL.Definition {
        public typealias QueryValue = Optional

        public static var allColumns: [SQL.Column<Optional>] {
            Wrapped.TableColumns.allColumns.map(\.optional)
        }

        public static var writableColumns: [SQL.Column<Optional>] {
            Wrapped.TableColumns.writableColumns.map(\.optional)
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.Columns.Stored<Wrapped, Member>>
        ) -> SQL.Columns.Stored<Optional, Member?> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.Columns.Stored<Optional, Member?>(
                column.name,
                keyPath: \.[member: \Member.self, column: column.keyPath]
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.Columns.Generated<Wrapped, Member>>
        ) -> SQL.Columns.Generated<Optional, Member?> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.Columns.Generated<Optional, Member?>(
                column.name,
                keyPath: \.[member: \Member.self, column: column.keyPath]
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.Columns.Group<Wrapped, Member>>
        ) -> SQL.Columns.Nullable<Optional, Member> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.Columns.Nullable(
                base: SQL.Columns.Group<Optional, Member?>(
                    column.groupName,
                    keyPath: \.[member: \Member.self, column: column.keyPath]
                )
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<
                Wrapped.TableColumns, SQL.Columns.Nullable<Wrapped, Member>
            >
        ) -> SQL.Columns.Nullable<Optional, Member> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.Columns.Nullable(
                base: SQL.Columns.Group<Optional, Member?>(
                    column.groupName,
                    keyPath: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.Columns.Case<Wrapped, Member>>
        ) -> SQL.Columns.Stored<Optional, Member??> {
            let column = Wrapped.columns[keyPath: keyPath].base
            return SQL.Columns.Stored<Optional, Member??>(
                column.name,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<
                Wrapped.TableColumns, SQL.Columns.Variant<Wrapped, Member>
            >
        ) -> SQL.Columns.Group<Optional, Member??> {
            let column = Wrapped.columns[keyPath: keyPath].base
            return SQL.Columns.Group<Optional, Member??>(
                column.groupName,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        }

        public subscript<Member: SQL.Query.Expression>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, Member>
        ) -> some SQL.Query.Expression<Member.QueryValue?> {
            Member?.some(Wrapped.columns[keyPath: keyPath])
        }

        @_disfavoredOverload
        public subscript<QueryValue>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, some SQL.Query.Expression<QueryValue?>>
        ) -> some SQL.Query.Expression<QueryValue?> {
            Wrapped.columns[keyPath: keyPath]
        }
    }
}
