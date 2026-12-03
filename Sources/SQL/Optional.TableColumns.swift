public import Byte
public import ISO_9075_Foundation

extension Optional where Wrapped: SQL.Table {
    @dynamicMemberLookup
    public struct TableColumns: SQL.TableDefinition {
        public typealias QueryValue = Optional

        public static var allColumns: [SQL.Column<Optional>] {
            Wrapped.TableColumns.allColumns.map(\.optional)
        }

        public static var writableColumns: [SQL.Column<Optional>] {
            Wrapped.TableColumns.writableColumns.map(\.optional)
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.TableColumn<Wrapped, Member>>
        ) -> SQL.TableColumn<Optional, Member?> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.TableColumn<Optional, Member?>(
                column.name,
                keyPath: \.[member: \Member.self, column: column.keyPath]
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.GeneratedColumn<Wrapped, Member>>
        ) -> SQL.GeneratedColumn<Optional, Member?> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.GeneratedColumn<Optional, Member?>(
                column.name,
                keyPath: \.[member: \Member.self, column: column.keyPath]
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.ColumnGroup<Wrapped, Member>>
        ) -> SQL.OptionalColumnGroup<Optional, Member> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.OptionalColumnGroup(
                base: SQL.ColumnGroup<Optional, Member?>(
                    column.groupName,
                    keyPath: \.[member: \Member.self, column: column.keyPath]
                )
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<
                Wrapped.TableColumns, SQL.OptionalColumnGroup<Wrapped, Member>
            >
        ) -> SQL.OptionalColumnGroup<Optional, Member> {
            let column = Wrapped.columns[keyPath: keyPath]
            return SQL.OptionalColumnGroup(
                base: SQL.ColumnGroup<Optional, Member?>(
                    column.groupName,
                    keyPath: \.[flattenedMember: \Member.self, column: column.keyPath]
                )
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, SQL.CaseColumn<Wrapped, Member>>
        ) -> SQL.TableColumn<Optional, Member??> {
            let column = Wrapped.columns[keyPath: keyPath].base
            return SQL.TableColumn<Optional, Member??>(
                column.name,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        }

        public subscript<Member>(
            dynamicMember keyPath: KeyPath<
                Wrapped.TableColumns, SQL.CaseColumnGroup<Wrapped, Member>
            >
        ) -> SQL.ColumnGroup<Optional, Member??> {
            let column = Wrapped.columns[keyPath: keyPath].base
            return SQL.ColumnGroup<Optional, Member??>(
                column.groupName,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        }

        public subscript<Member: SQL.QueryExpression>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, Member>
        ) -> some SQL.QueryExpression<Member.QueryValue?> {
            Member?.some(Wrapped.columns[keyPath: keyPath])
        }

        @_disfavoredOverload
        public subscript<QueryValue>(
            dynamicMember keyPath: KeyPath<Wrapped.TableColumns, some SQL.QueryExpression<QueryValue?>>
        ) -> some SQL.QueryExpression<QueryValue?> {
            Wrapped.columns[keyPath: keyPath]
        }
    }
}
