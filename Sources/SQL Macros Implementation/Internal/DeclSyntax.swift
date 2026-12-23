import SwiftSyntax

extension DeclSyntax {
    var declaredTypeName: Swift.String? {
        self.as(EnumDeclSyntax.self)?.name.text
            ?? self.as(StructDeclSyntax.self)?.name.text
            ?? self.as(ClassDeclSyntax.self)?.name.text
            ?? self.as(TypeAliasDeclSyntax.self)?.name.text
    }
}
