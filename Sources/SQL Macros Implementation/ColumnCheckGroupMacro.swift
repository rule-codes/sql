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

            for argumentIndex in arguments.indices {
                let argument = arguments[argumentIndex]
                let message: String
                switch argument.label?.text {
                case nil:
                    message = "Column name cannot be applied to a column group"

                case "generated":
                    message = "Argument 'generated' cannot be applied to a column group"

                default:
                    continue
                }
                var newAttribute = attribute
                var newArguments = arguments
                newArguments.remove(at: argumentIndex)
                if newArguments.isEmpty {
                    newAttribute.leftParen = nil
                    newAttribute.arguments = nil
                    newAttribute.rightParen = nil
                } else {
                    newArguments[newArguments.index(before: newArguments.endIndex)].trailingComma =
                        nil
                    newAttribute.arguments = .argumentList(newArguments)
                }
                context.diagnose(
                    Diagnostic(
                        node: argument,
                        message: MacroExpansionErrorMessage(message),
                        fixIt: .replace(
                            message: MacroExpansionFixItMessage(
                                "Remove '\(argument.trimmed.with(\.trailingComma, nil))'"
                            ),
                            oldNode: attribute,
                            newNode: newAttribute
                        )
                    )
                )
            }
        }
        return []
    }
}
