import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

extension Note {
    static func note(_ message: Swift.String, at node: Syntax, position: AbsolutePosition? = nil) -> Note {
        Note(node: node, position: position, message: MacroExpansionNoteMessage(message))
    }
}
