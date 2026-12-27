import SwiftSyntax
import SwiftSyntaxBuilder

extension SyntaxExpressibleByStringInterpolation {
    static func parsed(_ source: Swift.String) -> Self {
        "\(raw: source)"
    }
}
