public import ISO_9075

extension SQL {
    public struct CTE: SQL.Query.Expression, Sendable {
        let tableName: ISO.`9075`.Fragment
        let select: ISO.`9075`.Fragment
        let materialization: Materialization?

        init(tableName: ISO.`9075`.Fragment, select: ISO.`9075`.Fragment, materialization: Materialization? = nil) {
            self.tableName = tableName
            self.select = select
            self.materialization = materialization
        }
    }
}

extension SQL.CTE {
    public typealias QueryValue = ()

    public var queryFragment: ISO.`9075`.Fragment {
        guard !select.isEmpty else { return "" }
        return "\(tableName) AS \(materialization?.queryFragment ?? "")(\(.newline)\(select.indented())\(.newline))"
    }

    var isRecursive: Bool {
        let name = tableName.debugDescription
        let select = select.debugDescription
        return select.contains("FROM \(name)") || select.contains("JOIN \(name)")
    }
}
