import SwiftSyntax
import SwiftSyntaxBuilder

extension TypeSyntax {
    var isOptionalType: Bool {
        self.is(OptionalTypeSyntax.self)
            || self.as(IdentifierTypeSyntax.self).map {
                ["Optional", "Swift.Optional"].contains($0.name.text)
            }
                ?? false
    }

    func asOptionalType() -> Self {
        guard !isOptionalType
        else { return self }
        return TypeSyntax(
            OptionalTypeSyntax(wrappedType: with(\.trailingTrivia, ""))
                .with(\.trailingTrivia, trailingTrivia)
        )
    }

    func asNonOptionalType() -> Self {
        self.as(OptionalTypeSyntax.self)?.wrappedType ?? self
    }

    func asDesugaredOptionalType() -> Self {
        guard let optionalType = self.as(OptionalTypeSyntax.self)
        else { return self }
        return "Optional<\(optionalType.wrappedType.trimmed)>"
    }
}

extension TypeSyntax {
    var identifier: String? {
        for token in tokens(viewMode: .all) {
            switch token.tokenKind {
            case .identifier(let identifier)
            where !["Optional", "Swift.Optional"].contains(identifier):
                return identifier

            default:
                break
            }
        }
        return nil
    }
}
