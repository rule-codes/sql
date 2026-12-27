import SwiftSyntax
import SwiftSyntaxBuilder

extension LabeledExprSyntax {
    func optional() -> Self {
        guard label?.text == "as", var member = expression.as(MemberAccessExprSyntax.self), let base = member.base else { return self }
        member.base = ExprSyntax.parsed("Optional<\(base)>")
        return with(\.expression, ExprSyntax(member))
    }
}
