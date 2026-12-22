public import Optic
import SQL
import SQL_Mapping

@attached(extension, conformances: SQL.Mapped, names: named(body))
public macro Mapped<Value>(_ value: Value.Type) = #externalMacro(module: "SQL_Mapping_Macros_Implementation", type: "Mapped")

@attached(peer)
public macro Convert<Column, Property, Reason: Swift.Error>(
    _ conversion: Optic<Column, Column, Property, Property>.Isomorphism.Partial<Reason, Never>
) = #externalMacro(module: "SQL_Mapping_Macros_Implementation", type: "Convert")
