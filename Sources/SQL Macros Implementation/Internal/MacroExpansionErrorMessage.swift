import SwiftSyntaxMacros

extension MacroExpansionErrorMessage {
    static func stating(_ message: Swift.String) -> MacroExpansionErrorMessage {
        MacroExpansionErrorMessage(message)
    }
}
