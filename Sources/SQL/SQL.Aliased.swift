public import Cardinal
public import ISO_9075_2
import Standard_Library_Extensions

extension SQL.Table {
    public static func `as`<Name: SQL.Alias>(_ name: Name.Type) -> SQL.Aliased<Self, Name>.Type {
        SQL.Aliased.self
    }
}

extension SQL {
    public struct Aliased<
        Base,
        Name: SQL.Alias
    >: _OptionalPromotable {
        let base: Base
    }
}

extension SQL.Aliased {
    package subscript<Member: SQL.Query.Representable>(
        member _: KeyPath<Member, Member>,
        column keyPath: KeyPath<Base, Member.QueryOutput>
    ) -> Member.QueryOutput {
        base[keyPath: keyPath]
    }
}

extension SQL.Aliased: SQL.Table, SQL.Query.Partial, SQL.Statement where Base: SQL.Table {
    public typealias Draft = SQL.Aliased<Base.Draft, Name>

    public static var columns: Definition {
        Definition()
    }

    public static var primary: SQL.Primary {
        SQL.Primary(name: Base.primary.name, correlation: Name.name)
    }

    public static var all: SQL.SelectOf<Self> {
        Base.all.as(Name.self)
    }

}

extension SQL.Aliased: _Selection where Base: _Selection {}

extension SQL.Aliased: SQL.Keyed.Table where Base: SQL.Keyed.Table {}

extension SQL.Aliased: SQL.Draft where Base: SQL.Draft {
    public typealias SourceTable = SQL.Aliased<Base.SourceTable, Name>
    public init(_ primaryTable: SQL.Aliased<Base.SourceTable, Name>) {
        self.init(base: Base(primaryTable.base))
    }
}

extension SQL.Aliased: SQL.Query.Expression where Base: SQL.Query.Expression {
    public typealias QueryValue = Self

    public var fragment: ISO.`9075`.`2`.Fragment {
        base.fragment
    }

    public static var _columnWidth: Cardinal {
        Base._columnWidth
    }

    public var _allFragments: [ISO.`9075`.`2`.Fragment] {
        base._allFragments
    }
}

extension SQL.Aliased: SQL.Query.Bindable where Base: SQL.Query.Bindable {
    public var parameter: ISO.`9075`.`2`.Value {
        base.parameter
    }
}

extension SQL.Aliased: SQL.Query.Decodable where Base: SQL.Query.Decodable {
    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        try self.init(base: Base(decoder: &decoder))
    }
}

extension SQL.Aliased: SQL.Query.Representable where Base: SQL.Query.Representable {
    public typealias QueryOutput = Base.QueryOutput

    public init(output: Base.QueryOutput) {
        self.init(base: Base(output: output))
    }

    public var output: Base.QueryOutput {
        base.output
    }
}

extension SQL.Aliased: Sendable where Base: Sendable {}

extension SQL.Aliased: Equatable where Base: Equatable {}

extension SQL.Aliased: Hashable where Base: Hashable {}

#if !hasFeature(Embedded)
    extension SQL.Aliased: Decodable where Base: Decodable {
        public init(from decoder: any Decoder) throws {
            do {
                self.init(base: try decoder.singleValueContainer().decode(Base.self))
            } catch {
                self.init(base: try Base(from: decoder))
            }
        }
    }
#endif

#if !hasFeature(Embedded)
    extension SQL.Aliased: Encodable where Base: Encodable {
        public func encode(to encoder: any Encoder) throws {
            do {
                var container = encoder.singleValueContainer()
                try container.encode(self.base)
            } catch {
                try self.base.encode(to: encoder)
            }
        }
    }
#endif

extension ISO.`9075`.`2`.Fragment {
    package func aliasing<T: SQL.Table, Name: SQL.Alias>(
        _ table: T.Type,
        as alias: Name.Type
    ) -> ISO.`9075`.`2`.Fragment {
        var query = self
        let key = ObjectIdentifier(T.self)
        for index in query.segments.indices {
            guard
                case .identifier(let identifier) = query.segments[index],
                identifier.key == key
            else { continue }
            query.segments[index] = .identifier(
                ISO.`9075`.`2`.Identifier(Name.name, key: ObjectIdentifier(SQL.Aliased<T, Name>.self))
            )
        }
        return query
    }
}
