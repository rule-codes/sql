import SwiftSyntax

extension AttributeSyntax {
    func isApplication(of name: Swift.String) -> Bool {
        attributeName.tokens(viewMode: .all).map(\.tokenKind) == [.identifier(name)]
    }
}
