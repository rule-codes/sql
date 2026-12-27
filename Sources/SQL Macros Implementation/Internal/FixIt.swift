import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

extension FixIt {
    static func replacing(_ old: Syntax, with new: Syntax, _ message: Swift.String) -> FixIt {
        .replace(message: MacroExpansionFixItMessage(message), oldNode: old, newNode: new)
    }
}
