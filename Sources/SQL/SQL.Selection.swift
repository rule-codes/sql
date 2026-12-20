public import Cardinal
public import ISO_9075

extension SQL {
    public protocol Selection<QueryValue>: SQL.Query.Expression where QueryValue: SQL.Table {
        var all: [ISO.`9075`.Fragment] { get }
    }
}

extension SQL.Selection {
    public var queryFragment: ISO.`9075`.Fragment {
        guard _isSelecting else { return all.joined(separator: ", ") }
        return zip(all, QueryValue.TableColumns.all)
            .map { "\($0) AS \(quote: $1.name)" }
            .joined(separator: ", ")
    }

    public static var _columnWidth: Cardinal {
        QueryValue._columnWidth
    }

    public var _allFragments: [ISO.`9075`.Fragment] {
        all
    }
}

extension SQL.Table {
    public typealias Columns = Selection
}
