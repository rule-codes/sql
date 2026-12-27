import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum CaseCheckFailMacro {}

extension CaseCheckFailMacro: PeerMacro {
    package static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        var fixIts: [FixIt] = []
        if let optionalType = declaration.as(EnumCaseDeclSyntax.self)?
            .elements.first?
            .parameterClause?.parameters.first?
            .type.as(OptionalTypeSyntax.self)
        {
            let wrappedType = optionalType.wrappedType.trimmed
            fixIts.append(
                .replacing(
                    Syntax(optionalType),
                    with: Syntax(wrappedType),
                    "Replace '\(optionalType.trimmed)' with '\(wrappedType)'"
                )
            )
        }
        context.diagnose(
            .error(
                "Associated value must not be optional",
                at: Syntax(declaration),
                notes: [.note("A 'nil' value is indistinguishable from an absent case", at: Syntax(declaration))],
                fixIts: fixIts
            )
        )
        return []
    }
}
