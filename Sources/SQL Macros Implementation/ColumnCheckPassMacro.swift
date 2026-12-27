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

    func applying(_ attribute: AttributeSyntax, _ message: String) -> FixIt {
        .replacing(Syntax(declaration), with: Syntax(declaration.applyingColumnFixIt(attribute)), message)
    }

    var fixIts = [
        applying(
            "@Column(as: <#SQL.Query.Representable.Type#>)",
            "Apply '@Column(as:)' to specify a representation"
        )
    ]
    if !declaration.is(EnumCaseDeclSyntax.self) {
        fixIts.append(applying("@Ephemeral", "Apply '@Ephemeral' to exclude from table"))
    }

    let type: String? =
        if let memberAccess = argument.as(MemberAccessExprSyntax.self),
            memberAccess.declName.baseName.tokenKind == .keyword(.self)
        {
            memberAccess.base?.trimmedDescription
        } else {
            nil
        }
    let defaultValue = declaration.as(VariableDeclSyntax.self)?
        .bindings.first?.initializer?.value.trimmedDescription
    let subject = (type ?? defaultValue).map { "'\($0)'" } ?? "Type"

    let message: String
    switch suggestion {
    case .none where type == nil:
        message = "\(subject) is not a '@Selection' or representable as a column"

    case .none:
        message = "\(subject) is not representable as a column"

    case .rawRepresentation:
        message = "\(subject) is not representable as a column; conform it to 'SQL.Query.Bindable' to store it as its raw value"
        if let type {
            let representation = applying(
                .parsed("@Column(as: \(type).RawRepresentation.self)"),
                "Apply '@Column(as: \(type).RawRepresentation.self)' to store as its raw value"
            )
            fixIts = [representation] + fixIts
        }
    }
    context.report(.error(message, at: Syntax(declaration), fixIts: fixIts))
}

extension DeclSyntaxProtocol {
    func applyingColumnFixIt(_ attribute: AttributeSyntax) -> DeclSyntax {
        let attribute = attribute.with(\.trailingTrivia, .space)
        func rebuilt(_ attributes: AttributeListSyntax) -> AttributeListSyntax {
            let kept = attributes.filter { element in
                guard case .attribute(let attribute) = element else { return true }
                let name = attribute.attributeName.trimmedDescription
                return name != "ColumnCheck" && name != "CaseCheck" && name != "Column"
            }
            return [.attribute(attribute)] + kept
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
