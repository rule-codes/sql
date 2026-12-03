public import ISO_9075_Foundation
import Standard_Library_Extensions

extension SQL {
    public protocol AliasName {
        static var aliasName: String { get }
    }
}

extension SQL.AliasName {
    public static var aliasName: String {
        _typeName(Self.self, qualified: false).lowercasingLeadingUppercase
    }
}

extension SQL.Table {
    public static func `as`<Name: SQL.AliasName>(_ aliasName: Name.Type) -> SQL.TableAlias<Self, Name>.Type {
        SQL.TableAlias.self
    }
}

extension SQL {
    public struct TableAlias<
        Base,
        Name: SQL.AliasName
    >: _OptionalPromotable {
        let base: Base
    }
}

extension SQL.TableAlias {
    package subscript<Member: SQL.QueryRepresentable>(
        member _: KeyPath<Member, Member>,
        column keyPath: KeyPath<Base, Member.QueryOutput>
    ) -> Member.QueryOutput {
        base[keyPath: keyPath]
    }
}

extension SQL.TableAlias: SQL.Table, SQL.PartialSelectStatement, SQL.Statement where Base: SQL.Table {
    public typealias Draft = SQL.TableAlias<Base.Draft, Name>

    public static var columns: TableColumns {
        TableColumns()
    }

    public static var tableName: String {
        Base.tableName
    }

    public static var tableAlias: String? {
        Name.aliasName
    }

    public static var all: SQL.SelectOf<Self> {
        Base.all.as(Name.self)
    }

    @dynamicMemberLookup
    public struct TableColumns: Sendable, SQL.TableDefinition {
    }

    public struct Selection: SQL.TableExpression {
        fileprivate var base: Base.Selection

        public init(_ base: Base.Selection) {
            self.base = base
        }
    }
}

extension SQL.TableAlias.TableColumns {
    public typealias QueryValue = SQL.TableAlias<Base, Name>

    public static var allColumns: [SQL.Column<SQL.TableAlias<Base, Name>>] {
        Base.TableColumns.allColumns.map { $0.aliased(Name.self) }
    }

    public static var writableColumns: [SQL.Column<SQL.TableAlias<Base, Name>>] {
        Base.TableColumns.writableColumns.map { $0.aliased(Name.self) }
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.TableColumn<Base, Member>>
    ) -> SQL.TableColumn<SQL.TableAlias<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.TableColumn<SQL.TableAlias<Base, Name>, Member>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.GeneratedColumn<Base, Member>>
    ) -> SQL.GeneratedColumn<SQL.TableAlias<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.GeneratedColumn<SQL.TableAlias<Base, Name>, Member>(
            column.name,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.ColumnGroup<Base, Member>>
    ) -> SQL.ColumnGroup<SQL.TableAlias<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.ColumnGroup<SQL.TableAlias<Base, Name>, Member>(
            column.groupName,
            keyPath: \.[member: \Member.self, column: column.keyPath]
        )
    }

    public subscript<Member>(
        dynamicMember keyPath: KeyPath<Base.TableColumns, SQL.OptionalColumnGroup<Base, Member>>
    ) -> SQL.OptionalColumnGroup<SQL.TableAlias<Base, Name>, Member> {
        let column = Base.columns[keyPath: keyPath]
        return SQL.OptionalColumnGroup(
            base: SQL.ColumnGroup<SQL.TableAlias<Base, Name>, Member?>(
                column.groupName,
                keyPath: \.[member: \Member?.self, column: column.keyPath]
            )
        )
    }
}

extension SQL.TableAlias.Selection {
    public typealias QueryValue = SQL.TableAlias<Base, Name>

    public var allColumns: [ISO.`9075`.Fragment] {
        base.allColumns
    }
}

extension SQL.TableAlias: _Selection where Base: _Selection {}

extension SQL.TableAlias: SQL.PrimaryKeyedTable where Base: SQL.PrimaryKeyedTable {}

extension SQL.TableAlias: SQL.TableDraft where Base: SQL.TableDraft {
    public typealias SourceTable = SQL.TableAlias<Base.SourceTable, Name>
    public init(_ primaryTable: SQL.TableAlias<Base.SourceTable, Name>) {
        self.init(base: Base(primaryTable.base))
    }
}

extension SQL.TableAlias.TableColumns: SQL.PrimaryKeyedTableDefinition
where Base.TableColumns: SQL.PrimaryKeyedTableDefinition {
    public typealias PrimaryKey = Base.PrimaryKey

    public var primaryKey: SQL.TableAlias<Base, Name>.PrimaryColumn {
        SQL.TableAlias<Base, Name>.PrimaryColumn()
    }
}

extension SQL.TableAlias where Base: SQL.Table, Base.TableColumns: SQL.PrimaryKeyedTableDefinition {
    public struct PrimaryColumn: _TableColumnExpression {
    }
}

extension SQL.TableAlias.PrimaryColumn {
    public typealias Root = SQL.TableAlias<Base, Name>

    public typealias Value = Base.PrimaryKey

    public var _names: [String] {
        Base.columns.primaryKey._names
    }

    public var defaultValue: Base.PrimaryKey.QueryOutput? {
        Base.columns.primaryKey.defaultValue
    }

    public var keyPath: KeyPath<SQL.TableAlias<Base, Name>, Base.PrimaryKey.QueryOutput> {
        \.[member: \Base.PrimaryKey.self, column: Base.columns.primaryKey.keyPath]
    }

    public var queryFragment: ISO.`9075`.Fragment {
        Base.columns.primaryKey._names
            .map { "\(SQL.TableAlias<Base, Name>.self).\(quote: $0)" }
            .joined(separator: ", ")
    }
}

extension SQL.TableAlias.PrimaryColumn: SQL.TableColumnExpression
where Base.TableColumns.PrimaryColumn: SQL.TableColumnExpression {
    public var name: String {
        Base.columns.primaryKey.name
    }
}

extension SQL.TableAlias.PrimaryColumn: SQL.WritableTableColumnExpression
where Base.TableColumns.PrimaryColumn: SQL.WritableTableColumnExpression {}

extension SQL.TableAlias: SQL.QueryExpression where Base: SQL.QueryExpression {
    public typealias QueryValue = Self

    public var queryFragment: ISO.`9075`.Fragment {
        base.queryFragment
    }

    public static var _columnWidth: Int {
        Base._columnWidth
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        base._allFragments
    }
}

extension SQL.TableAlias: SQL.QueryBindable where Base: SQL.QueryBindable {
    public var queryBinding: ISO.`9075`.Value {
        base.queryBinding
    }
}

extension SQL.TableAlias: SQL.QueryDecodable where Base: SQL.QueryDecodable {
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        try self.init(base: Base(decoder: &decoder))
    }
}

extension SQL.TableAlias: SQL.QueryRepresentable where Base: SQL.QueryRepresentable {
    public typealias QueryOutput = Base.QueryOutput

    public init(queryOutput: Base.QueryOutput) {
        self.init(base: Base(queryOutput: queryOutput))
    }

    public var queryOutput: Base.QueryOutput {
        base.queryOutput
    }
}

extension SQL.TableAlias: Sendable where Base: Sendable {}

extension SQL.TableAlias: Equatable where Base: Equatable {}

extension SQL.TableAlias: Hashable where Base: Hashable {}

extension SQL.TableAlias: Decodable where Base: Decodable {
    public init(from decoder: any Decoder) throws {
        do {
            self.init(base: try decoder.singleValueContainer().decode(Base.self))
        } catch {
            self.init(base: try Base(from: decoder))
        }
    }
}

extension SQL.TableAlias: Encodable where Base: Encodable {
    public func encode(to encoder: any Encoder) throws {
        do {
            var container = encoder.singleValueContainer()
            try container.encode(self.base)
        } catch {
            try self.base.encode(to: encoder)
        }
    }
}

extension ISO.`9075`.Fragment {
    package func aliasing<T: SQL.Table, Name: SQL.AliasName>(
        _ table: T.Type,
        as alias: Name.Type
    ) -> ISO.`9075`.Fragment {
        var query = self
        let key = ObjectIdentifier(T.self)
        for index in query.segments.indices {
            guard
                case .identifier(let identifier) = query.segments[index],
                identifier.key == key
            else { continue }
            query.segments[index] = .identifier(
                ISO.`9075`.Identifier(Name.aliasName, key: ObjectIdentifier(SQL.TableAlias<T, Name>.self))
            )
        }
        return query
    }
}
