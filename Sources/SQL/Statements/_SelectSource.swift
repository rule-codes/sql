import ISO_9075_2

public protocol _SelectSource {
    static var _fromTable: _FromTable? { get }
}

extension _SelectSource {
    public static var _fromTable: _FromTable? { nil }
}

extension SQL.Table {
    public static var _fromTable: _FromTable? {
        let primary = primary
        return _FromTable(
            columns: { _allColumnsFragment },
            reference: primary.schema.map { "\(quote: $0).\(primary.fragment)" } ?? primary.fragment,
            alias: primary.correlation
        )
    }
}

extension Optional: _SelectSource where Wrapped: SQL.Table {}

extension SQL.Aliased: _SelectSource where Base: SQL.Table {}
