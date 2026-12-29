import SwiftSyntax
import SwiftSyntaxBuilder

extension TypeSyntax {
    var isOptionalType: Bool {
        self.is(OptionalTypeSyntax.self)
            || self.as(IdentifierTypeSyntax.self)?.name.text == "Optional"
    }

    func asOptionalType() -> Self {
        guard !isOptionalType
        else { return self }
        return TypeSyntax(
            OptionalTypeSyntax(wrappedType: with(\.trailingTrivia, ""))
                .with(\.trailingTrivia, trailingTrivia)
        )
    }

    func asDesugaredOptionalType() -> Self {
        guard let optionalType = self.as(OptionalTypeSyntax.self)
        else { return self }
        return .parsed("Optional<\(optionalType.wrappedType.trimmed)>")
    }
}
