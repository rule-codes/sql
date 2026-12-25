public import ISO_9075_2
public import Optic
public import SQL

@attached(
    extension,
    conformances: SQL.Table,
    SQL.Query.Partial,
    _SelectSource,
    SQL.Keyed.Table,
    names: named(init(_:)),
    named(init(decoder:))
)
@attached(
    member,
    conformances: Decodable,
    Encodable,
    SQL.Table,
    SQL.Query.Partial,
    _SelectSource,
    SQL.Keyed.Table,
    names: named(_$ColumnTypes),
    arbitrary,
    named(_$ColumnWitness),
    named(Draft),
    named(From),
    named(QueryValue),
    named(Selection),
    named(Definition),
    named(_columnWidth),
    named(columns),
    named(primary),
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
    SQL.Query.Partial,
    _SelectSource,
    SQL.Keyed.Table,
    names: named(init(_:)),
    named(init(decoder:))
)
@attached(
    member,
    conformances: Decodable,
    Encodable,
    _Selection,
    SQL.Table,
    SQL.Query.Partial,
    _SelectSource,
    SQL.Keyed.Table,
    names: named(_$ColumnTypes),
    arbitrary,
    named(_$ColumnWitness),
    named(Draft),
    named(From),
    named(QueryValue),
    named(Selection),
    named(Definition),
    named(_columnWidth),
    named(columns),
    named(primary),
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
    generated: SQL.Columns.Storage? = nil,
    primaryKey: Bool = false,
    lazyInitializable: Bool? = nil
) =
    #externalMacro(
        module: "SQL_Macros_Implementation",
        type: "ColumnMacro"
    )

@attached(peer)
public macro Column<Representation: SQL.Query.Representable>(
    _ name: String = "",
    as representableType: Representation.Type,
    generated: SQL.Columns.Storage? = nil,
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
public macro bind<QueryValue: SQL.Query.Bindable>(
    _ queryValue: QueryValue.QueryOutput,
    as queryValueType: QueryValue.Type = QueryValue.self
) -> SQL.Query.Binding<QueryValue> =
    #externalMacro(module: "SQL_Macros_Implementation", type: "BindMacro")

@freestanding(expression)
public macro sql<QueryValue>(
    _ fragment: ISO.`9075`.`2`.Fragment,
    as queryValueType: QueryValue.Type = QueryValue.self
) -> SQL.Expression<QueryValue> =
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
    conformances: Decodable,
    Encodable,
    names: named(_$ColumnTypes),
    arbitrary,
    named(_$ColumnWitness),
    named(From),
    named(QueryValue),
    named(Selection),
    named(Definition),
    named(_columnWidth),
    named(columns),
    named(CodingKeys)
)
@attached(
    extension,
    conformances: SQL.Draft,
    SQL.Query.Partial,
    names: named(init(_:)),
    named(init(decoder:))
)
public macro _Draft<T>(_ primaryTable: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "TableMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailMacro")

#if !hasFeature(Embedded)
    @_documentation(visibility: private)
    @attached(peer)
    public macro ColumnCheck<T: Codable>(_ type: T.Type) =
        #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailMacro")
#endif

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Query.Bindable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")

#if !hasFeature(Embedded)
    @_documentation(visibility: private)
    @attached(peer)
    public macro ColumnCheck<T: SQL.Query.Bindable & Codable>(_ type: T.Type) =
        #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
#endif

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Table>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckGroupMacro")

#if !hasFeature(Embedded)
    @_documentation(visibility: private)
    @attached(peer)
    public macro ColumnCheck<T: SQL.Table & Codable>(_ type: T.Type) =
        #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckGroupMacro")
#endif

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Table & RawRepresentable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckGroupMacro")
where T.RawValue: SQL.Query.Bindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Query.Bindable>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Table>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckGroupMacro")

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: RawRepresentable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.RawValue: SQL.Query.Bindable

#if !hasFeature(Embedded)
    @_documentation(visibility: private)
    @attached(peer)
    public macro ColumnCheck<T: RawRepresentable & Codable>(_ type: T.Type) =
        #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
    where T.RawValue: SQL.Query.Bindable
#endif

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Query.Bindable & RawRepresentable>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.RawValue: SQL.Query.Bindable

#if !hasFeature(Embedded)
    @_documentation(visibility: private)
    @attached(peer)
    public macro ColumnCheck<T: SQL.Query.Bindable & RawRepresentable & Codable>(_ type: T.Type) =
        #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
    where T.RawValue: SQL.Query.Bindable
#endif

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL::_OptionalProtocol>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.Query.Bindable

#if !hasFeature(Embedded)
    @_documentation(visibility: private)
    @attached(peer)
    public macro ColumnCheck<T: SQL::_OptionalProtocol & Codable>(_ type: T.Type) =
        #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
    where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.Query.Bindable
#endif

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL::_OptionalProtocol & SQL.Query.Bindable>(
    _ type: T.Type
) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.Query.Bindable

#if !hasFeature(Embedded)
    @_documentation(visibility: private)
    @attached(peer)
    public macro ColumnCheck<T: SQL::_OptionalProtocol & SQL.Query.Bindable & Codable>(
        _ type: T.Type
    ) =
        #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
    where T.Wrapped: RawRepresentable, T.Wrapped.RawValue: SQL.Query.Bindable
#endif

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: RawRepresentable>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckFailRawRepresentableMacro")
where T.RawValue: SQL.Query.Bindable

@_documentation(visibility: private)
@attached(peer)
public macro ColumnCheck<T: SQL.Query.Bindable & RawRepresentable>(_ value: T) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")
where T.RawValue: SQL.Query.Bindable

@_documentation(visibility: private)
@attached(peer)
public macro CaseCheck<T>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "ColumnCheckPassMacro")

@_documentation(visibility: private)
@attached(peer)
public macro CaseCheck<T: SQL::_OptionalProtocol>(_ type: T.Type) =
    #externalMacro(module: "SQL_Macros_Implementation", type: "CaseCheckFailMacro")

@attached(extension, conformances: SQL.Mapped, names: named(Fields), named(fields), named(body))
public macro Mapped<Value>(_ value: Value.Type) = #externalMacro(module: "SQL_Macros_Implementation", type: "MappedMacro")

@attached(peer)
public macro Convert<Column, Property, Reason: Swift.Error>(
    _ conversion: Optic<Column, Column, Property, Property>.Isomorphism.Partial<Reason, Never>
) = #externalMacro(module: "SQL_Macros_Implementation", type: "ConvertMacro")

@freestanding(expression)
public macro matching<Input, Record: SQL.Mapped>(
    _ asked: Input,
    _ record: Record.Type,
    _ fields: PartialKeyPath<Input>...,
    except: PartialKeyPath<Input>...
) -> SQL.Where<Record> = #externalMacro(module: "SQL_Macros_Implementation", type: "MatchingMacro")

@freestanding(expression)
public macro matching<Input, Record: SQL.Mapped>(
    _ asked: Input,
    _ record: Record.Type,
    _ fields: PartialKeyPath<Input>...,
    then: PartialKeyPath<Input>,
    _ rest: PartialKeyPath<Input>...
) -> (first: SQL.Where<Record>, then: SQL.Where<Record>) = #externalMacro(module: "SQL_Macros_Implementation", type: "MatchingMacro")
