import SwiftSyntax

extension IfConfigClauseSyntax.Elements {
    var availability: IfConfigClauseSyntax.Elements? {
        switch self {
        case .attributes(let attributes):
            guard let availability = attributes.availability else { return nil }
            return .attributes(availability)

        default:
            return nil
        }
    }
}
