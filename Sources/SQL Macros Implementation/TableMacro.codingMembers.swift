import SwiftSyntax
import SwiftSyntaxBuilder

extension TableMacro {
    static func codingMembers(
        of declaration: some DeclGroupSyntax,
        keys: [(identifier: TokenSyntax, column: ExprSyntax?)],
        cases: [(identifier: TokenSyntax, label: TokenSyntax?, payloadType: TypeSyntax)],
        lacking: [TypeSyntax],
        access: String
    ) -> [DeclSyntax] {
        let lacking = Set(lacking.compactMap { $0.trimmedDescription.split(separator: ".").last.map(Swift.String.init) })
        let isDecodable = !lacking.contains("Decodable")
        let isEncodable = !lacking.contains("Encodable")
        guard
            isDecodable || isEncodable,
            keys.contains(where: { $0.column != nil }),
            !declaration.memberBlock.members.contains(where: { $0.decl.declaredTypeName == "CodingKeys" })
        else { return [] }

        let keyCases = keys.map { key in
            key.column.map { "case \(key.identifier.text) = \($0.trimmedDescription)" }
                ?? "case \(key.identifier.text)"
        }
        var members = [
            DeclSyntax.parsed(
                """
                \(nonisolated)private enum CodingKeys: Swift.String, Swift.CodingKey {
                \(keyCases.joined(separator: "\n"))
                }
                """
            )
        ]
        guard declaration.is(EnumDeclSyntax.self) else { return members }

        if isDecodable, !declaration.implements("init", label: "from") {
            let branches = cases.map { element in
                let label = element.label.map { "\($0.text): " } ?? ""
                return """
                    if let value = try container.decodeIfPresent(\(element.payloadType).self, forKey: .\(element.identifier.text)) {
                    self = .\(element.identifier.text)(\(label)value)
                    }
                    """
            }
            members.append(
                DeclSyntax.parsed(
                    """
                    \(access)\(nonisolated)init(from decoder: any Swift.Decoder) throws {
                    let container = try decoder.container(keyedBy: CodingKeys.self)
                    \(branches.joined(separator: " else ")) else {
                    throw Swift.DecodingError.dataCorrupted(
                    Swift.DecodingError.Context(codingPath: container.codingPath, debugDescription: "No case has a value")
                    )
                    }
                    }
                    """
                )
            )
        }
        if isEncodable, !declaration.implements("encode", label: "to") {
            let branches = cases.map { element in
                """
                case .\(element.identifier.text)(let value):
                try container.encode(value, forKey: .\(element.identifier.text))
                """
            }
            members.append(
                DeclSyntax.parsed(
                    """
                    \(access)\(nonisolated)func encode(to encoder: any Swift.Encoder) throws {
                    var container = encoder.container(keyedBy: CodingKeys.self)
                    switch self {
                    \(branches.joined(separator: "\n"))
                    }
                    }
                    """
                )
            )
        }
        return members
    }
}
