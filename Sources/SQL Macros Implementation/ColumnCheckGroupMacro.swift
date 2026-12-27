import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum ColumnCheckGroupMacro {}

extension ColumnCheckGroupMacro: PeerMacro {
    package static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let property = declaration.as(VariableDeclSyntax.self) else { return [] }
        for attribute in property.attributes {
            guard
                let attribute = attribute.as(AttributeSyntax.self),
                let attributeName = attribute.attributeName.as(IdentifierTypeSyntax.self)?.name
                    .text,
                attributeName == "Column",
                case .argumentList(let arguments) = attribute.arguments
            else { continue }

            for argument in arguments {
                let message: String
                switch argument.label?.text {
                case nil:
                    message = "Column name cannot be applied to a column group"

                case "generated":
                    message = "Argument 'generated' cannot be applied to a column group"

                default:
                    continue
                }
                context.report(
                    .error(
                        message,
                        at: Syntax(argument),
                        fixIts: [
                            .replacing(
                                Syntax(attribute),
                                with: Syntax(attribute.removing(argument, from: arguments)),
                                "Remove '\(argument.trimmed.with(\.trailingComma, nil))'"
                            )
                        ]
                    )
                )
            }
        }
        return []
    }
}
