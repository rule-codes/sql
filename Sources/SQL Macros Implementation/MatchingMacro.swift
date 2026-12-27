import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum MatchingMacro {}

extension MatchingMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        let listed = node.arguments.dropFirst(2)
        guard !listed.isEmpty,
            let asked = node.arguments.first?.expression.trimmedDescription,
            let record = node.arguments.dropFirst().first?.expression.as(MemberAccessExprSyntax.self),
            record.declName.baseName.text == "self",
            let table = record.base?.trimmedDescription
        else {
            throw MacroExpansionErrorMessage.stating("'#matching' takes what is asked, the record's type and every field of what is asked, as in '#matching(asked, Record.self, \\.name)'")
        }
        let fields = try listed.prefix { $0.label == nil }.map(name)
        let separated = listed.drop { $0.label == nil }
        let apart = try separated.map(name)
        if let stranger = apart.first(where: { !fields.contains($0) }) {
            throw MacroExpansionErrorMessage.stating("'#matching' sets '\(stranger)' apart, which its list of fields does not name")
        }
        func rows(_ matched: [String]) -> String {
            let labels = fields.map { "\($0):" }.joined()
            let rows = matched.map { field in
                ", \(table).fields.\(field).rows(holding: \(asked).\(field), in: \(table).columns.\(field))"
            }.joined()
            return "SQL::SQL.Where<\(table)>(every: type(of: \(asked)).init(\(labels)), of: \(asked)\(rows))"
        }
        let first = rows(fields.filter { !apart.contains($0) })
        guard separated.first?.label?.text == "then" else { return .parsed(first) }
        return .parsed("(first: \(first), then: \(rows(apart)))")
    }

    private static func name(_ argument: LabeledExprSyntax) throws(MacroExpansionErrorMessage) -> String {
        guard let path = argument.expression.as(KeyPathExprSyntax.self), path.components.count == 1,
            let field = path.components.first?.component.as(KeyPathPropertyComponentSyntax.self)
        else {
            throw MacroExpansionErrorMessage.stating("'#matching' names each field by a key path of one step, as in '\\.name'")
        }
        return field.declName.baseName.text
    }
}
