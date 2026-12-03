public import ISO_9075_Foundation
public import SQL

@attached(
    extension,
    conformances: SQL.Table,
    SQL.PartialSelectStatement,
    _SelectSource,
    SQL.PrimaryKeyedTable,
    names: named(init(_:)),
    named(init(decoder:))
)
@attached(
    member,
    conformances: SQL.Table,
    SQL.PartialSelectStatement,
    _SelectSource,
    SQL.PrimaryKeyedTable,
    names: named(_$ColumnTypes),
    arbitrary,
    named(_$ColumnWitness),
    named(Draft),
    named(From),
    named(QueryValue),
    named(Selection),
    named(TableColumns),
    named(_columnWidth),
    named(columns),
    named(schemaName),
    named(tableName),
    named(CodingKeys),
    named(_$ColumnChecks),
    named(init(from:)),
    named(encode(to:))
)
@attached(memberAttribute)
public macro Table(
    _ name: String = "",
    schema schemaName: String = ""
) =
    #externalMacro(
        module: "SQL_Macros_Implementation",
        type: "TableMacro"
    )

@attached(
    extension,
    conformances: _Selection,
    SQL.Table,
    SQL.PartialSelectStatement,
    _SelectSource,
    SQL.PrimaryKeyedTable,
    names: named(init(_:)),
    named(init(decoder:))
)
@attached(
    member,
    conformances: _Selection,
    SQL.Table,
    SQL.PartialSelectStatement,
    _SelectSource,
    SQL.PrimaryKeyedTable,
    names: named(_$ColumnTypes),
    arbitrary,
    named(_$ColumnWitness),
    named(Draft),
    named(From),
    named(QueryValue),
    named(Selection),
    named(TableColumns),
    named(_columnWidth),
    named(columns),
    named(schemaName),
    named(tableName),
    named(CodingKeys),
    named(_$ColumnChecks),
    named(init(from:)),
    named(encode(to:))
)
@attached(memberAttribute)
public macro Selection(
    _ name: String = ""
) =
    #externalMacro(
        module: "SQL_Macros_Implementation",
        type: "TableMacro"
    )

@attached(peer)
public macro Column(
    _ name: String = "",
    generated: SQL.GeneratedColumnStorage? = nil,
    primaryKey: Bool = false,
    lazyInitializable: Bool? = nil
) =
    #externalMacro(
        module: "SQL_Macros_Implementation",
        type: "ColumnMacro"
    )

@attached(peer)
public macro Column<Representation: SQL.QueryRepresentable>(
    _ name: String = "",
    as representableType: Representation.Type,
    generated: SQL.GeneratedColumnStorage? = nil,
    primaryKey: Bool = false,
    lazyInitializable: Bool? = nil
) =
    #externalMacro(
        module: "SQL_Macros_Implementation",
        type: "ColumnMacro"
    )

@attached(peer)
public macro Ephemeral() =
    #externalMacro(
        module: "SQL_Macros_Implementation",
        type: "EphemeralMacro"
    )

@freestanding(expression)
public macro bind<QueryValue: SQL.QueryBindable>(
    _ queryValue: QueryValue.QueryOutput,
    as queryValueType: QueryValue.Type = QueryValue.self
) -> SQL.BindQueryExpression<QueryValue> =
    #externalMacro(module: "SQL_Macros_Implementation", type: "BindMacro")

@freestanding(expression)
public macro sql<QueryValue>(
    _ queryFragment: ISO.`9075`.Fragment,
    as queryValueType: QueryValue.Type = QueryValue.self
) -> SQL.SQLQueryExpression<QueryValue> =
    #externalMacro(module: "SQL_Macros_Implementation", type: "SQLMacro")

@attached(accessor, names: named(get))
public macro _ColumnDefinition() =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnDefinitionMacro")

@attached(accessor, names: named(get))
public macro _PrimaryKeyDefault() =
    #externalMacro(module: "SQL_Macros_Implementation", type: "PrimaryKeyDefaultMacro")

@_documentation(visibility: private)
@attached(accessor, names: named(get))
public macro _ColumnDefault() =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnDefaultMacro")

@attached(
    member,
    names: named(_$ColumnTypes),
    arbitrary,
    named(_$ColumnWitness),
    named(From),
    named(QueryValue),
    named(Selection),
    named(TableColumns),
    named(_columnWidth),
    named(columns)
)
@attached(
    extension,
    conformances: SQL.TableDraft,
    SQL.PartialSelectStatement,
    names: named(init(_:)),
    named(init(decoder:))
)
public macro _Draft<T>(_ primaryTable: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "TableMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: Codable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.QueryBindable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.QueryBindable & Codable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Table>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckGroupMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Table & Codable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckGroupMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.QueryBindable>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Table>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckGroupMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: RawRepresentable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: RawRepresentable & Codable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.QueryBindable & RawRepresentable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.QueryBindable & RawRepresentable & Codable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL::_OptionalProtocol>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL::_OptionalProtocol & Codable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL::_OptionalProtocol & SQL.QueryBindable>(
    _ type: T.Type
) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL::_OptionalProtocol & SQL.QueryBindable & Codable>(
    _ type: T.Type
) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: RawRepresentable>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.QueryBindable & RawRepresentable>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.RawValue: SQL.QueryBindable

@_documentation(visibility: private)
@attached(peer)
public macro CaseCheck<T>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")

@_documentation(visibility: private)
@attached(peer)
public macro CaseCheck<T: SQL::_OptionalProtocol>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "CaseCheckFailMacro")
