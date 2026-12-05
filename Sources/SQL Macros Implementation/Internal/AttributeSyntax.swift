import SwiftSyntax

extension AttributeSyntax {
    var availability: AttributeSyntax? {
        guard attributeName.identifier == "available" else { return nil }
        return self
    }
}
