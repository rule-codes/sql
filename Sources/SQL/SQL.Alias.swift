import ISO_9075_2
import Standard_Library_Extensions

extension SQL {
    public protocol Alias {
        static var name: String { get }
    }
}

extension SQL.Alias {
    public static var name: String {
        _typeName(Self.self, qualified: false).lowercased(.word)
    }
}
