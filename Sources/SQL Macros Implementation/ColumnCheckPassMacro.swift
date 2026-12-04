import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum ColumnCheckPassMacro {}

extension ColumnCheckPassMacro: PeerMacro {
    package static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        []
    }
}

func diagnoseUnrepresentableColumn(
    of node: AttributeSyntax,
    on declaration: some DeclSyntaxProtocol,
    suggesting suggestion: UnrepresentableSuggestion,
    in context: some MacroExpansionContext
) {
    guard case .argumentList(let arguments) = node.arguments,
        let argument = arguments.first?.expression
    else { return }

    var fixIts: [FixIt] = [
        .replace(
            message: MacroExpansionFixItMessage("Apply '@Column(as:)' to specify a representation"),
            oldNode: declaration,
            newNode: declaration.applyingColumnFixIt("@Column(as: <#SQL.Query.Representable.Type#>)")
        )
    ]

    if !declaration.is(EnumCaseDeclSyntax.self) {
        fixIts.append(
            .replace(
                message: MacroExpansionFixItMessage("Apply '@Ephemeral' to exclude from table"),
                oldNode: declaration,
                newNode: declaration.applyingColumnFixIt("@Ephemeral")
            )
        )
    }

    guard
        let memberAccess = argument.as(MemberAccessExprSyntax.self),
        memberAccess.declName.baseName.tokenKind == .keyword(.self),
        let base = memberAccess.base
    else {
        let defaultValue = declaration.as(VariableDeclSyntax.self)?
            .bindings.first?.initializer?.value.trimmedDescription
        context.diagnose(
            Diagnostic(
                node: Syntax(declaration),
                message: MacroExpansionErrorMessage(
                    suggestion == .rawRepresentation
                        ? """
                        \(defaultValue.map { "'\($0)'" } ?? "Type") is not representable as a column; conform \
                        it to 'SQL.Query.Bindable' to store it as its raw value
                        """
                        : """
                        \(defaultValue.map { "'\($0)'" } ?? "Type") is not a '@Selection' or representable as \
                        a column
                        """
                ),
                fixIts: fixIts
            )
        )
        return
    }
    let type = base.trimmedDescription

    let message: String
    switch suggestion {
    case .none:
        message = "'\(type)' is not representable as a column"

    case .rawRepresentation:
        message = """
            '\(type)' is not representable as a column; conform it to 'SQL.Query.Bindable' to store it as its \
            raw value
            """
        fixIts.insert(
            .replace(
                message: MacroExpansionFixItMessage(
                    "Apply '@Column(as: \(type).RawRepresentation.self)' to store as its raw value"
                ),
                oldNode: declaration,
                newNode: declaration.applyingColumnFixIt(
                    "@Column(as: \(raw: type).RawRepresentation.self)"
                )
            ),
            at: 0
        )
    }

    context.diagnose(
        Diagnostic(
            node: Syntax(declaration),
            message: MacroExpansionErrorMessage(message),
            fixIts: fixIts
        )
    )
}

extension DeclSyntaxProtocol {
    func applyingColumnFixIt(_ attribute: AttributeSyntax) -> DeclSyntax {
        let attribute = attribute.with(\.trailingTrivia, .space)
        func rebuilt(_ attributes: AttributeListSyntax) -> AttributeListSyntax {
            var filtered = Array(attributes).filter { element in
                guard case .attribute(let attribute) = element else { return true }
                let name = attribute.attributeName.trimmedDescription
                return name != "ColumnCheck" && name != "CaseCheck" && name != "Column"
            }
            filtered.insert(.attribute(attribute), at: filtered.startIndex)
            return AttributeListSyntax(filtered)
        }
        if let variable = self.as(VariableDeclSyntax.self) {
            let leading = variable.leadingTrivia
            let variable = variable.with(\.leadingTrivia, [])
            return DeclSyntax(
                variable
                    .with(\.attributes, rebuilt(variable.attributes))
                    .with(\.leadingTrivia, leading)
            )
        }
        if let caseDecl = self.as(EnumCaseDeclSyntax.self) {
            let leading = caseDecl.leadingTrivia
            let caseDecl = caseDecl.with(\.leadingTrivia, [])
            return DeclSyntax(
                caseDecl
                    .with(\.attributes, rebuilt(caseDecl.attributes))
                    .with(\.leadingTrivia, leading)
            )
        }
        return DeclSyntax(self)
    }
}
