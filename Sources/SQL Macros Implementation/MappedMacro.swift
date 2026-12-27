import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum MappedMacro {}

extension MappedMacro: ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard declaration.is(StructDeclSyntax.self),
            case .argumentList(let arguments) = node.arguments,
            let member = arguments.first?.expression.as(MemberAccessExprSyntax.self),
            member.declName.baseName.text == "self",
            let value = member.base?.trimmedDescription
        else {
            throw MacroExpansionErrorMessage.stating("'@Mapped' takes the value's type, as in '@Mapped(Value.self)', and stands on a struct")
        }
        let access = declaration.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
        let stored = declaration.memberBlock.members
            .compactMap { $0.decl.as(VariableDeclSyntax.self) }
            .filter { variable in !variable.modifiers.contains { $0.name.text == "static" } }
            .flatMap { variable in
                variable.bindings.filter { $0.accessorBlock == nil }.map { binding in
                    (name: binding.pattern.trimmedDescription, conversion: variable.attributes.conversion)
                }
            }
        let labels = stored.map { "\($0.name):" }.joined()
        let record = type.trimmedDescription
        let fields = stored.map { field in
            "\(access)let \(field.name) = \(record).Field(\\.\(field.name), \\.\(field.name)\(field.conversion.map { ", \($0)" } ?? ""))"
        }.joined(separator: "\n    ")
        let uses = stored.map { "fields.\($0.name)" }.joined(separator: "\n      ")
        return [
            try ExtensionDeclSyntax(
                .parsed(
                    """
                    extension \(type.trimmed)\(protocols.isEmpty ? "" : ": SQL::SQL.Mapped") {
                      \(access)struct Fields {
                        \(fields)
                      }
                      \(access)static var fields: \(record).Fields { \(record).Fields() }
                      \(access)static var body: SQL::SQL.Mapping<Self, \(value)> {
                        let fields = Self.fields
                        return SQL::SQL.Mapping(Self.init(\(labels)), value: \(value).init(\(labels))) {
                          \(uses)
                        }
                      }
                    }
                    """
                )
            )
        ]
    }
}

extension AttributeListSyntax {
    fileprivate var conversion: String? {
        lazy.compactMap { element -> String? in
            guard case .attribute(let attribute) = element, attribute.attributeName.trimmedDescription == "Convert",
                case .argumentList(let arguments) = attribute.arguments
            else { return nil }
            return arguments.first?.expression.trimmedDescription
        }.first
    }
}
