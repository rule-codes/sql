import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum ColumnDefinitionMacro {}

extension ColumnDefinitionMacro: AccessorMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        guard
            let property = declaration.as(VariableDeclSyntax.self),
            let binding = property.bindings.first,
            let initializer = binding.initializer?.value
        else {
            context.report(.error("'@_ColumnDefinition' must be applied to an initialized property", at: Syntax(node)))
            return []
        }
        return [.parsed("get { \(initializer.trimmed) }")]
    }
}
