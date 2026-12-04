import SwiftSyntax

extension SyntaxProtocol {
    var declGroupAccessLevelModifier: DeclModifierSyntax? {
        self.as(StructDeclSyntax.self)?.accessLevelModifier
            ?? self.as(EnumDeclSyntax.self)?.accessLevelModifier
            ?? self.as(ClassDeclSyntax.self)?.accessLevelModifier
            ?? self.as(ActorDeclSyntax.self)?.accessLevelModifier
            ?? self.as(ExtensionDeclSyntax.self)?.accessLevelModifier
    }
}
