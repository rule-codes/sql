public import ISO_9075_Foundation
import Standard_Library_Extensions

extension SQL.Aliased where Base: SQL.Table {
    public struct Selection: SQL.Selection {
        var base: Base.Selection

        public init(_ base: Base.Selection) {
            self.base = base
        }
    }
}

extension SQL.Aliased.Selection {
    public typealias QueryValue = SQL.Aliased<Base, Name>

    public var all: [ISO.`9075`.Fragment] {
        base.all
    }
}
