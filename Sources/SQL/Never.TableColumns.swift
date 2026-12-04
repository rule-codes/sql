public import ISO_9075_Foundation

extension Never: SQL.Table {
    public typealias QueryValue = Never

    public struct TableColumns: SQL.Definition {
    }

    public static var columns: TableColumns {
        TableColumns()
    }

    public static let tableName = "nevers"

    public init(decoder: inout some SQL.Query.Decoder & ~Escapable) throws(SQL.Query.Decoding.Error) {
        throw .typeMismatch(expected: "Never")
    }
}

extension Never.TableColumns {
    public typealias QueryValue = Never

    public static var allColumns: [SQL.Column<Never>] { [] }

    public static var writableColumns: [SQL.Column<Never>] { [] }
}

extension Never.Selection {
    public typealias QueryValue = Never

    public var allColumns: [ISO.`9075`.Fragment] { [] }
}

extension Never: _Selection {}
