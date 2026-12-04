public import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

public enum BindMacro: ExpressionMacro {
}

extension BindMacro {
    public static func expansion<N: FreestandingMacroExpansionSyntax, C: MacroExpansionContext>(
        of node: N,
        in context: C
    ) -> ExprSyntax {
        guard let argument = node.arguments.first?.expression else { fatalError("#bind takes one argument.") }
        let `as` = node.arguments.dropFirst().first
        return "\(moduleName)::SQL.BindQueryExpression(\(argument)\(raw: `as`.map { ", \($0)" } ?? ""))"
    }
}
