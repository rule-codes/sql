public import Byte
public import ISO_9075_Foundation

public protocol _OptionalProtocol<Wrapped> {
    associatedtype Wrapped
    var _wrapped: Wrapped? { get }
    static var _none: Self { get }
    static func _some(_ wrapped: Wrapped) -> Self
}

extension Optional: _OptionalProtocol {
    public var _wrapped: Wrapped? { self }
    public static var _none: Self { .none }
    public static func _some(_ wrapped: Wrapped) -> Self { .some(wrapped) }
}

extension Optional: _OptionalPromotable {
    public typealias _Optionalized = Self
}

extension [Byte]: _OptionalPromotable {}

extension Optional: SQL.QueryBindable where Wrapped: SQL.QueryBindable {
    public typealias QueryValue = Wrapped.QueryValue?

    public var queryBinding: ISO.`9075`.Value {
        self?.queryBinding ?? .null
    }
}

extension Optional: SQL.QueryDecodable where Wrapped: SQL.QueryDecodable {
    @inlinable
    public init(decoder: inout some SQL.QueryDecoder & ~Escapable) throws(SQL.QueryDecodingError) {
        do {
            self = try Wrapped(decoder: &decoder)
        } catch SQL.QueryDecodingError.missingRequiredColumn {
            self = nil
        }
    }
}

extension Optional: SQL.QueryExpression where Wrapped: SQL.QueryExpression {
    public typealias QueryValue = Wrapped.QueryValue?

    public var queryFragment: ISO.`9075`.Fragment {
        _allFragments.joined(separator: ", ")
    }

    public static var _columnWidth: Int {
        Wrapped._columnWidth
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        self?._allFragments ?? Array(repeating: "NULL", count: Self._columnWidth)
    }
}

extension Optional: SQL.QueryRepresentable where Wrapped: SQL.QueryRepresentable {
    public typealias QueryOutput = Wrapped.QueryOutput?

    @inlinable
    public init(queryOutput: Wrapped.QueryOutput?) {
        self =
            if let queryOutput {
                Wrapped(queryOutput: queryOutput)
            } else {
                nil
            }
    }

    @inlinable
    public var queryOutput: Wrapped.QueryOutput? {
        self?.queryOutput
    }

    @inlinable
    public static func queryFragment(decoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        Wrapped.queryFragment(decoding: queryFragment)
    }

    public static func _queryFragment(jsonEncoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        Wrapped._queryFragment(jsonEncoding: queryFragment)
    }

    public static func _queryFragment(jsonDecoding queryFragment: ISO.`9075`.Fragment) -> ISO.`9075`.Fragment {
        Wrapped._queryFragment(jsonDecoding: queryFragment)
    }
}

extension Optional: SQL.Table, SQL.PartialSelectStatement, SQL.Statement where Wrapped: SQL.Table {
    public typealias Draft = Wrapped.Draft?

    public static var tableName: String {
        Wrapped.tableName
    }

    public static var tableAlias: String? {
        Wrapped.tableAlias
    }

    public static var columns: TableColumns {
        TableColumns()
    }

    subscript<Member: SQL.QueryRepresentable>(
        member _: KeyPath<Member, Member>,
        column keyPath: KeyPath<Wrapped, Member.QueryOutput>
    ) -> Member.QueryOutput? {
        self?[keyPath: keyPath]
    }

    public typealias Selection = Wrapped.Selection?
}

extension Optional: _Selection where Wrapped: _Selection {}

extension Optional: SQL.PrimaryKeyedTable where Wrapped: SQL.PrimaryKeyedTable {}

extension Optional: SQL.TableDraft where Wrapped: SQL.TableDraft {
    public typealias SourceTable = Wrapped.SourceTable?
    public init(_ primaryTable: Wrapped.SourceTable?) {
        self = primaryTable.map(Wrapped.init)
    }
}

extension Optional.TableColumns: SQL.PrimaryKeyedTableDefinition
where Wrapped.TableColumns: SQL.PrimaryKeyedTableDefinition {
    public typealias PrimaryKey = Wrapped.PrimaryKey?

    public var primaryKey: PrimaryColumn {
        PrimaryColumn()
    }
}

extension Optional.TableColumns.PrimaryColumn {
    public typealias Root = Optional

    public typealias Value = Wrapped.PrimaryKey?

    public var _names: [String] {
        Wrapped.columns.primaryKey._names
    }

    public var defaultValue: Wrapped.PrimaryKey.QueryOutput?? {
        Wrapped.columns.primaryKey.defaultValue
    }

    public var keyPath: KeyPath<Wrapped?, Wrapped.PrimaryKey.QueryOutput?> {
        \.[member: \Wrapped.PrimaryKey.self, column: Wrapped.columns.primaryKey.keyPath]
    }

    public var queryFragment: ISO.`9075`.Fragment {
        Wrapped.columns.primaryKey.queryFragment
    }
}

extension Optional.TableColumns.PrimaryColumn: SQL.TableColumnExpression
where Wrapped.TableColumns.PrimaryColumn: SQL.TableColumnExpression {
    public var name: String {
        Wrapped.columns.primaryKey.name
    }
}

extension Optional.TableColumns.PrimaryColumn: SQL.WritableTableColumnExpression
where Wrapped.TableColumns.PrimaryColumn: SQL.WritableTableColumnExpression {}

extension Optional: SQL.TableExpression where Wrapped: SQL.TableExpression {
    public var allColumns: [ISO.`9075`.Fragment] {
        self?.allColumns
            ?? Wrapped.QueryValue.TableColumns.allColumns.map { "NULL AS \(quote: $0.name)" }
    }
}

extension SQL.QueryExpression where QueryValue: _OptionalProtocol {
    public func map<T>(
        _ transform: (_UnwrapExpression<Self>) -> some SQL.QueryExpression<T>
    ) -> some SQL.QueryExpression<T?>
    where QueryValue: SQL.QueryRepresentable & SQL.QueryExpression {
        SQL.Case(self.is(nil))
            .when(SQL.SQLQueryExpression("1"), then: SQL.SQLQueryExpression("NULL"))
            .else(SQL.SQLQueryExpression(transform(_UnwrapExpression(base: self)).queryFragment))
    }

    public func flatMap<T>(
        _ transform: (_UnwrapExpression<Self>) -> some SQL.QueryExpression<T?>
    ) -> some SQL.QueryExpression<T?> {
        SQL.SQLQueryExpression(transform(_UnwrapExpression(base: self)).queryFragment)
    }
}

extension _UnwrapExpression {
    public typealias QueryValue = Base.QueryValue.Wrapped

    public var queryFragment: ISO.`9075`.Fragment { base.queryFragment }
}
