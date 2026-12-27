import SwiftSyntax

extension AttributeSyntax {
    func isApplication(of name: Swift.String) -> Bool {
        attributeName.tokens(viewMode: .all).map(\.tokenKind) == [.identifier(name)]
    }

    func removing(_ argument: LabeledExprSyntax, from arguments: LabeledExprListSyntax) -> AttributeSyntax {
        var attribute = self
        var kept = Array(arguments).filter { $0 != argument }
        if let last = kept.popLast() {
            attribute.arguments = .argumentList(LabeledExprListSyntax(kept + [last.with(\.trailingComma, nil)]))
        } else {
            attribute.leftParen = nil
            attribute.arguments = nil
            attribute.rightParen = nil
            attribute.trailingTrivia = trailingTrivia
        }
        return attribute
    }
}
