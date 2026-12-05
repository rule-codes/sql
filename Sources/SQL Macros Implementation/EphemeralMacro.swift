import SwiftSyntax
public import SwiftSyntaxMacros

package enum EphemeralMacro {}

extension EphemeralMacro: PeerMacro {
    public static func expansion<D: DeclSyntaxProtocol, C: MacroExpansionContext>(
        of node: AttributeSyntax,
        providingPeersOf declaration: D,
        in context: C
    ) throws -> [DeclSyntax] {
        []
    }
}
