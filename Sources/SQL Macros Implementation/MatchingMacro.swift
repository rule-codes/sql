public import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum MatchingMacro {}

extension MatchingMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        let arguments = Swift.Array(node.arguments)
        guard arguments.count > 2,
            let record = arguments[1].expression.as(MemberAccessExprSyntax.self),
            record.declName.baseName.text == "self",
            let table = record.base?.trimmedDescription
        else {
            throw MacroExpansionErrorMessage("'#matching' takes what is asked, the record's type and every field of what is asked, as in '#matching(asked, Record.self, \\.name)'")
        }
        let asked = arguments[0].expression.trimmedDescription
        let split = arguments.firstIndex { $0.label != nil } ?? arguments.endIndex
        let fields = try arguments[2..<split].map(name)
        let apart = try arguments[split...].map(name)
        if let stranger = apart.first(where: { !fields.contains($0) }) {
            throw MacroExpansionErrorMessage("'#matching' sets '\(stranger)' apart, which its list of fields does not name")
        }
        func rows(_ matched: [String]) -> String {
            let labels = fields.map { "\($0):" }.joined()
            let rows = matched.map { field in
                ", \(table).fields.\(field).rows(holding: \(asked).\(field), in: \(table).columns.\(field))"
            }.joined()
            return "SQL::SQL.Where<\(table)>(every: type(of: \(asked)).init(\(labels)), of: \(asked)\(rows))"
        }
        let first = rows(fields.filter { !apart.contains($0) })
        guard split < arguments.endIndex, arguments[split].label?.text == "then" else { return "\(raw: first)" }
        return "(first: \(raw: first), then: \(raw: rows(apart)))"
    }

    private static func name(_ argument: LabeledExprSyntax) throws(MacroExpansionErrorMessage) -> String {
        guard let path = argument.expression.as(KeyPathExprSyntax.self), path.components.count == 1,
            let field = path.components.first?.component.as(KeyPathPropertyComponentSyntax.self)
        else {
            throw MacroExpansionErrorMessage("'#matching' names each field by a key path of one step, as in '\\.name'")
        }
        return field.declName.baseName.text
    }
}
