import SwiftSyntax
import SwiftSyntaxBuilder

extension VariableDeclSyntax {
    func hasMacroApplication(_ name: String) -> Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.isApplication(of: name) == true }
    }

    var isComputed: Bool {
        for binding in bindings {
            switch binding.accessorBlock?.accessors {
            case .getter:
                return true

            case .accessors(let accessors):
                for accessor in accessors {
                    if accessor.accessorSpecifier.tokenKind == .keyword(.get) {
                        return true
                    }
                }

            default:
                continue
            }
        }
        return false
    }

    var isStatic: Bool {
        modifiers.contains { modifier in
            modifier.name.tokenKind == .keyword(.static)
        }
    }

    func removingAccessors() -> Self {
        var variable = self
        variable.bindings = PatternBindingListSyntax(
            variable.bindings.map {
                var binding = $0
                binding.accessorBlock = nil
                return binding
            }
        )
        return variable
    }
}

extension VariableDeclSyntax {
    private func columns(_ change: (AttributeSyntax) -> AttributeSyntax) -> Self {
        with(
            \.attributes,
            AttributeListSyntax(
                attributes.map { element in
                    guard case .attribute(let attribute) = element, attribute.attributeName.as(IdentifierTypeSyntax.self)?.name.text == "Column"
                    else { return element }
                    return .attribute(change(attribute.trimmed))
                }
            )
        )
    }

    func unkeyed() -> Self {
        columns { attribute in
            var arguments: [LabeledExprSyntax] = []
            if case .argumentList(let list) = attribute.arguments {
                arguments = list.map { $0.label?.text == "primaryKey" ? $0.with(\.expression, ExprSyntax(BooleanLiteralExprSyntax(false))) : $0.optional() }
            }
            if !arguments.contains(where: { $0.label?.text == "primaryKey" }) {
                if let last = arguments.popLast() {
                    arguments.append(last.with(\.trailingComma, .commaToken(trailingTrivia: .space)))
                }
                arguments.append(LabeledExprSyntax(label: "primaryKey", expression: BooleanLiteralExprSyntax(false)))
            }
            return
                attribute
                .with(\.leftParen, .leftParenToken())
                .with(\.arguments, .argumentList(LabeledExprListSyntax(arguments)))
                .with(\.rightParen, .rightParenToken())
        }
    }

    func lazy() -> Self {
        columns { attribute in
            var attribute = attribute
            if case .argumentList(let arguments) = attribute.arguments {
                attribute.arguments = .argumentList(LabeledExprListSyntax(arguments.map { $0.optional() }))
            }
            return attribute.with(\.trailingTrivia, .space)
        }
    }
}
