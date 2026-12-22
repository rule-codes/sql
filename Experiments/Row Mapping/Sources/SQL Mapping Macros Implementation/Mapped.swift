import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

enum Mapped: ExtensionMacro {
    static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard case .argumentList(let arguments) = node.arguments,
            let value = arguments.first?.expression.as(MemberAccessExprSyntax.self)?.base?.trimmedDescription
        else { return [] }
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
        let fields = stored.map { "Field(\\.\($0.name), \\.\($0.name)\($0.conversion.map { ", \($0)" } ?? ""))" }.joined(separator: "\n            ")
        return [
            try ExtensionDeclSyntax(
                """
                extension \(type.trimmed)\(raw: protocols.isEmpty ? "" : ": SQL::SQL.Mapped") {
                    \(raw: access)static var body: SQL::SQL.Mapping<Self, \(raw: value)> {
                        SQL::SQL.Mapping(Self.init(\(raw: labels)), \(raw: value).init(\(raw: labels))) {
                        \(raw: fields)
                        }
                    }
                }
                """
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

enum Convert: PeerMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) -> [DeclSyntax] { [] }
}

@main
struct Plugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [Mapped.self, Convert.self]
}
