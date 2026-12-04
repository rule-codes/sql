public import ISO_9075_Foundation
import Standard_Library_Extensions

extension SQL {
    public protocol Alias {
        static var name: String { get }
    }
}

extension SQL.Alias {
    public static var name: String {
        _typeName(Self.self, qualified: false).lowercasingLeadingUppercase
    }

    @available(*, deprecated, renamed: "name")
    public static var aliasName: String {
        name
    }
}

extension SQL.Table {
    public static func `as`<Name: SQL.Alias>(_ name: Name.Type) -> SQL.Aliased<Self, Name>.Type {
        SQL.Aliased.self
    }
}

extension SQL {
    public struct Aliased<
        Base,
        Name: SQL.Alias
    >: _OptionalPromotable {
        let base: Base
    }
}

extension SQL.Aliased {
    package subscript<Member: SQL.Query.Representable>(
        member _: KeyPath<Member, Member>,
        column keyPath: KeyPath<Base, Member.QueryOutput>
    ) -> Member.QueryOutput {
        base[keyPath: keyPath]
    }
}

extension SQL.Aliased: SQL.Table, SQL.Query.Partial, SQL.Statement where Base: SQL.Table {
    public typealias Draft = SQL.Aliased<Base.Draft, Name>

    public static var columns: TableColumns {
        TableColumns()
    }

    public static var tableName: String {
        Base.tableName
    }

    public static var tableAlias: String? {
        Name.name
    }

    public static var all: SQL.SelectOf<Self> {
        Base.all.as(Name.self)
    }

    @dynamicMemberLookup
    public struct TableColumns: Sendable, SQL.Definition {
    }

    public struct Selection: SQL.Selection {
        fileprivate var base: Base.Selection

        public init(_ base: Base.Selection) {
            self.base = base
        }
    }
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

extension SQL.Aliased.Selection {
    public typealias QueryValue = SQL.Aliased<Base, Name>

    public var all: [ISO.`9075`.Fragment] {
        base.all
    }
}

extension SQL.Aliased: _Selection where Base: _Selection {}

extension SQL.Aliased: SQL.Keyed.Table where Base: SQL.Keyed.Table {}

extension SQL.Aliased: SQL.Draft where Base: SQL.Draft {
    public typealias SourceTable = SQL.Aliased<Base.SourceTable, Name>
    public init(_ primaryTable: SQL.Aliased<Base.SourceTable, Name>) {
        self.init(base: Base(primaryTable.base))
    }
}

extension SQL.Aliased.TableColumns: SQL.Keyed.Definition
where Base.TableColumns: SQL.Keyed.Definition {
    public typealias PrimaryKey = Base.PrimaryKey

    public var primaryKey: SQL.Aliased<Base, Name>.PrimaryColumn {
        SQL.Aliased<Base, Name>.PrimaryColumn()
    }
}

extension SQL.Aliased where Base: SQL.Table, Base.TableColumns: SQL.Keyed.Definition {
    public struct PrimaryColumn: _TableColumnExpression {
    }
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

extension SQL.Aliased: SQL.Query.Expression where Base: SQL.Query.Expression {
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

extension SQL.Aliased: SQL.Query.Bindable where Base: SQL.Query.Bindable {
    public var queryBinding: ISO.`9075`.Value {
        base.queryBinding
    }
}

extension SQL.Aliased: SQL.Query.Decodable where Base: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        try self.init(base: Base(decoder: &decoder))
    }
}

extension SQL.Aliased: SQL.Query.Representable where Base: SQL.Query.Representable {
    public typealias QueryOutput = Base.QueryOutput

    public init(queryOutput: Base.QueryOutput) {
        self.init(base: Base(queryOutput: queryOutput))
    }

    public var queryOutput: Base.QueryOutput {
        base.queryOutput
    }
}

extension SQL.Aliased: Sendable where Base: Sendable {}

extension SQL.Aliased: Equatable where Base: Equatable {}

extension SQL.Aliased: Hashable where Base: Hashable {}

extension SQL.Aliased: Decodable where Base: Decodable {
    public init(from decoder: any Decoder) throws {
        do {
            self.init(base: try decoder.singleValueContainer().decode(Base.self))
        } catch {
            self.init(base: try Base(from: decoder))
        }
    }
}

extension SQL.Aliased: Encodable where Base: Encodable {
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
    package func aliasing<T: SQL.Table, Name: SQL.Alias>(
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
                ISO.`9075`.Identifier(Name.name, key: ObjectIdentifier(SQL.Aliased<T, Name>.self))
            )
        }
        return query
    }
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Aliased")
    public typealias TableAlias<Base, Name: SQL.Alias> = SQL.Aliased<Base, Name>

    @available(*, deprecated, renamed: "SQL.Alias")
    public typealias AliasName = SQL.Alias
}
