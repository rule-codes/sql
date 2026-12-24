public import ISO_9075_2

extension Never: SQL.Table {
    public typealias QueryValue = Never

    public struct Definition: SQL.Definition {
    }

    public static var columns: Definition {
        Definition()
    }

    public static let primary = SQL.Primary(name: "nevers")

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        throw .typeMismatch(expected: "Never")
    }
}

extension Never.Definition {
    public typealias QueryValue = Never

    public static var all: [SQL.Column<Never>] { [] }

    public static var writable: [SQL.Column<Never>] { [] }
}

extension Never.Selection {
    public typealias QueryValue = Never

    public var all: [ISO.`9075`.`2`.Fragment] { [] }
}

extension Never: _Selection {}

extension Never.Definition: Swift.Sendable {}
extension Never.Definition: Swift.Equatable {}
extension Never.Definition: Swift.Hashable {}
