import SwiftSyntax

extension IfConfigClauseSyntax {
    var availability: IfConfigClauseSyntax? {
        guard let availability = elements?.availability else { return nil }
        return with(\.elements, availability)
    }

    var clonedAsIf: IfConfigClauseSyntax {
        detached.with(\.poundKeyword, .poundIfToken())
    }
}
