import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

extension Diagnostic {
    static func error(
        _ message: Swift.String,
        at node: Syntax,
        notes: [Note] = [],
        fixIts: [FixIt] = []
    ) -> Diagnostic {
        Diagnostic(node: node, message: MacroExpansionErrorMessage.stating(message), notes: notes, fixIts: fixIts)
    }

    static func warning(
        _ message: Swift.String,
        at node: Syntax,
        position: AbsolutePosition? = nil,
        fixIts: [FixIt] = []
    ) -> Diagnostic {
        Diagnostic(node: node, position: position, message: MacroExpansionWarningMessage(message), fixIts: fixIts)
    }
}
