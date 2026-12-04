import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum BindMacro: ExpressionMacro {
}

extension BindMacro {
    public static func expansion<N: FreestandingMacroExpansionSyntax, C: MacroExpansionContext>(
        of node: N,
        in context: C
    ) throws(MacroExpansionErrorMessage) -> ExprSyntax {
        guard let argument = node.arguments.first?.expression else { throw MacroExpansionErrorMessage("#bind takes one argument.") }
        let `as` = node.arguments.dropFirst().first
        return "\(moduleName)::SQL.Query.Binding(\(argument)\(raw: `as`.map { ", \($0)" } ?? ""))"
    }
}
