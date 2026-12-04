public import ISO_9075_Foundation

extension SQL {
    public protocol Selection<QueryValue>: SQL.Query.Expression where QueryValue: SQL.Table {
        var allColumns: [ISO.`9075`.Fragment] { get }
    }
}

extension SQL.Selection {
    public var queryFragment: ISO.`9075`.Fragment {
        guard _isSelecting else { return allColumns.joined(separator: ", ") }
        return zip(allColumns, QueryValue.TableColumns.allColumns)
            .map { "\($0) AS \(quote: $1.name)" }
            .joined(separator: ", ")
    }

    public static var _columnWidth: Int {
        QueryValue._columnWidth
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        allColumns
    }
}

extension SQL.Table {
    public typealias Columns = Selection
}

extension SQL {
    @available(*, deprecated, renamed: "SQL.Selection")
    public typealias TableExpression = SQL.Selection
}
