import SwiftSyntax

extension DeclGroupSyntax {
    var isTableMacroSupported: Bool {
        self.is(StructDeclSyntax.self) || self.is(EnumDeclSyntax.self)
    }

    var declarationName: TokenSyntax? {
        self.as(StructDeclSyntax.self)?.name
            ?? self.as(EnumDeclSyntax.self)?.name
    }

    var hasExplicitPrimaryKey: Bool {
        memberBlock.members.contains { member in
            guard
                let property = member.decl.as(VariableDeclSyntax.self),
                !property.isStatic,
                !property.isComputed
            else { return false }
            return property.attributes.contains { element in
                guard
                    let attribute = element.as(AttributeSyntax.self),
                    attribute.attributeName.as(IdentifierTypeSyntax.self)?.name.text == "Column",
                    case .argumentList(let arguments) = attribute.arguments
                else { return false }
                return arguments.contains { argument in
                    argument.label?.text.trimmingBackticks() == "primaryKey"
                        && argument.expression.as(BooleanLiteralExprSyntax.self)?.literal.tokenKind
                            == .keyword(.true)
                }
            }
        }
    }

    func macroApplication(for name: String) -> AttributeSyntax? {
        for attribute in attributes {
            switch attribute {
            case .attribute(let attr):
                if attr.attributeName.tokens(viewMode: .all).map({ $0.tokenKind }) == [
                    .identifier(name)
                ] {
                    return attr
                }

            default:
                break
            }
        }
        return nil
    }

    func hasMacroApplication(_ name: String) -> Bool {
        macroApplication(for: name) != nil
    }

    var accessLevelModifier: DeclModifierSyntax? {
        modifiers.first { modifier in
            switch modifier.name.tokenKind {
            case .keyword(.public), .keyword(.package), .keyword(.internal),
                .keyword(.fileprivate), .keyword(.private), .keyword(.open):
                return true

            default:
                return false
            }
        }
    }
}

extension DeclGroupSyntax {
    func implements(_ name: Swift.String, label: Swift.String) -> Bool {
        memberBlock.members.contains { member in
            let signature: FunctionSignatureSyntax? =
                if name == "init" {
                    member.decl.as(InitializerDeclSyntax.self)?.signature
                } else {
                    member.decl.as(FunctionDeclSyntax.self).flatMap { $0.name.text == name ? $0.signature : nil }
                }
            guard let parameters = signature?.parameterClause.parameters, parameters.count == 1 else { return false }
            return parameters.first?.firstName.text == label
        }
    }
}
