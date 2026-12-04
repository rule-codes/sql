import ISO_9075_Foundation
import Standard_Library_Extensions

extension SQL {
    public protocol Alias {
        static var name: String { get }
    }
}

extension SQL.Alias {
    public static var name: String {
        _typeName(Self.self, qualified: false).lowercasingLeadingUppercase
    }

    @available(*, deprecated, renamed: "name")
    public static var aliasName: String {
        name
    }
}
