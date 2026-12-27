import SwiftSyntax
import SwiftSyntaxBuilder

extension SyntaxStringInterpolation {
    mutating func appendInterpolation<Node: SyntaxProtocol>(_ nodes: [Node], separator: String) {
        var lead = ""
        for node in nodes {
            appendInterpolation(raw: lead)
            appendInterpolation(node)
            lead = separator
        }
    }

    mutating func appendInterpolation<Node: SyntaxProtocol>(_ node: Node?) {
        appendInterpolation(node.map { [$0] } ?? [], separator: "")
    }
}
