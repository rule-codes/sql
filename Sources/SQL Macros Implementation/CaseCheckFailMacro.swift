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
                .replace(
                    message: MacroExpansionFixItMessage(
                        "Replace '\(optionalType.trimmed)' with '\(wrappedType)'"
                    ),
                    oldNode: optionalType,
                    newNode: wrappedType
                )
            )
        }
        context.diagnose(
            Diagnostic(
                node: Syntax(declaration),
                message: MacroExpansionErrorMessage("Associated value must not be optional"),
                notes: [
                    Note(
                        node: Syntax(declaration),
                        message: MacroExpansionNoteMessage(
                            "A 'nil' value is indistinguishable from an absent case"
                        )
                    )
                ],
                fixIts: fixIts
            )
        )
        return []
    }
}
