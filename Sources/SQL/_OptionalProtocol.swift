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

extension Optional: SQL.Query.Bindable where Wrapped: SQL.Query.Bindable {
    public typealias QueryValue = Wrapped.QueryValue?

    public var queryBinding: ISO.`9075`.Value {
        self?.queryBinding ?? .null
    }
}

extension Optional: SQL.Query.Decodable where Wrapped: SQL.Query.Decodable {
    @inlinable
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        do {
            self = try Wrapped(decoder: &decoder)
        } catch SQL.Query.Decoding.Error.missingRequiredColumn {
            self = nil
        }
    }
}

extension Optional: SQL.Query.Expression where Wrapped: SQL.Query.Expression {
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

extension Optional: SQL.Query.Representable where Wrapped: SQL.Query.Representable {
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

extension Optional: SQL.Table, SQL.Query.Partial, SQL.Statement where Wrapped: SQL.Table {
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

    subscript<Member: SQL.Query.Representable>(
        member _: KeyPath<Member, Member>,
        column keyPath: KeyPath<Wrapped, Member.QueryOutput>
    ) -> Member.QueryOutput? {
        self?[keyPath: keyPath]
    }

    public typealias Selection = Wrapped.Selection?
}

extension Optional: _Selection where Wrapped: _Selection {}

extension Optional: SQL.Keyed.Table where Wrapped: SQL.Keyed.Table {}

extension Optional: SQL.Draft where Wrapped: SQL.Draft {
    public typealias SourceTable = Wrapped.SourceTable?
    public init(_ primaryTable: Wrapped.SourceTable?) {
        self = primaryTable.map(Wrapped.init)
    }
}

extension Optional.TableColumns: SQL.Keyed.Definition
where Wrapped.TableColumns: SQL.Keyed.Definition {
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

extension Optional.TableColumns.PrimaryColumn: SQL.Columns.Expression
where Wrapped.TableColumns.PrimaryColumn: SQL.Columns.Expression {
    public var name: String {
        Wrapped.columns.primaryKey.name
    }
}

extension Optional.TableColumns.PrimaryColumn: SQL.Columns.Writable
where Wrapped.TableColumns.PrimaryColumn: SQL.Columns.Writable {}

extension Optional: SQL.Selection where Wrapped: SQL.Selection {
    public var allColumns: [ISO.`9075`.Fragment] {
        self?.allColumns
            ?? Wrapped.QueryValue.TableColumns.allColumns.map { "NULL AS \(quote: $0.name)" }
    }
}

extension SQL.Query.Expression where QueryValue: _OptionalProtocol {
    public func map<T>(
        _ transform: (_UnwrapExpression<Self>) -> some SQL.Query.Expression<T>
    ) -> some SQL.Query.Expression<T?>
    where QueryValue: SQL.Query.Representable & SQL.Query.Expression {
        SQL.Case(self.is(nil))
            .when(SQL.Expression("1"), then: SQL.Expression("NULL"))
            .else(SQL.Expression(transform(_UnwrapExpression(base: self)).queryFragment))
    }

    public func flatMap<T>(
        _ transform: (_UnwrapExpression<Self>) -> some SQL.Query.Expression<T?>
    ) -> some SQL.Query.Expression<T?> {
        SQL.Expression(transform(_UnwrapExpression(base: self)).queryFragment)
    }
}

extension _UnwrapExpression {
    public typealias QueryValue = Base.QueryValue.Wrapped

    public var queryFragment: ISO.`9075`.Fragment { base.queryFragment }
}
