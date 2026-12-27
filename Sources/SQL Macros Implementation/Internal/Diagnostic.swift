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

    static func unexpected(_ label: TokenSyntax) -> Diagnostic {
        .error("Unexpected argument: \(label)", at: Syntax(label))
    }

    static func unnamed(_ name: ExprSyntax) -> Diagnostic {
        .error("Argument must be a non-empty string literal", at: Syntax(name))
    }

    static func unsupported(_ label: Swift.String, _ value: ExprSyntax) -> Diagnostic {
        .error("Argument '\(label)' is not supported on enum table columns", at: Syntax(value))
    }
}
