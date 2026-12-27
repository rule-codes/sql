import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum ColumnDefaultMacro {}

extension ColumnDefaultMacro: AccessorMacro {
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
            context.report(.error("'@_ColumnDefault' must be applied to a property with an initializer", at: Syntax(node)))
            return []
        }
        return [.parsed("get { \(initializer.trimmed) }")]
    }
}
