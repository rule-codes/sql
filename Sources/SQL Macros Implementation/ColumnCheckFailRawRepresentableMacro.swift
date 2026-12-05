import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
public import SwiftSyntaxMacros

package enum ColumnCheckFailRawRepresentableMacro {}

extension ColumnCheckFailRawRepresentableMacro: PeerMacro {
    package static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        diagnoseUnrepresentableColumn(
            of: node,
            on: declaration,
            suggesting: .rawRepresentation,
            in: context
        )
        return []
    }
}
