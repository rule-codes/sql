import SwiftDiagnostics
import SwiftSyntaxMacros

extension MacroExpansionContext {
    func report(_ diagnostic: Diagnostic) {
        diagnose(diagnostic)
    }
}
