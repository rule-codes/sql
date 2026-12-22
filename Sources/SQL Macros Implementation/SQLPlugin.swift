import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
package struct SQLPlugin: CompilerPlugin {
    package init() {}

    package let providingMacros: [any Macro.Type] =
        [
            BindMacro.self,
            ColumnCheckFailMacro.self,
            ColumnCheckFailRawRepresentableMacro.self,
            ColumnCheckGroupMacro.self,
            ColumnCheckPassMacro.self,
            ColumnDefaultMacro.self,
            ColumnDefinitionMacro.self,
            ColumnMacro.self,
            ConvertMacro.self,
            EphemeralMacro.self,
            MappedMacro.self,
            MatchingMacro.self,
            PrimaryKeyDefaultMacro.self,
            SQLMacro.self,
            TableMacro.self,
        ]
        + casePathsMacros
}

private let casePathsMacros: [any Macro.Type] = [CaseCheckFailMacro.self]
