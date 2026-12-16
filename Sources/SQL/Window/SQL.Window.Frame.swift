internal import ISO_9075

extension SQL.Window {
    public struct Frame {
        public let unit: SQL.Window.Unit
        public let start: SQL.Window.Bound
        public let end: SQL.Window.Bound?
        public let exclusion: SQL.Window.Exclusion?

        public init(
            _ unit: SQL.Window.Unit,
            from start: SQL.Window.Bound,
            to end: SQL.Window.Bound? = nil,
            excluding exclusion: SQL.Window.Exclusion? = nil
        ) {
            self.unit = unit
            self.start = start
            self.end = end
            self.exclusion = exclusion
        }
    }
}

extension SQL.Window.Frame: Sendable {}

extension SQL.Window.Frame: Hashable {}

extension SQL.Window.Frame {
    var queryFragment: ISO.`9075`.Fragment {
        let extent: ISO.`9075`.Fragment =
            switch end {
            case let end?: "BETWEEN \(start.queryFragment) AND \(end.queryFragment)"
            case nil: start.queryFragment
            }
        let exclusion: ISO.`9075`.Fragment = self.exclusion.map { " \(raw: $0.clause)" } ?? ""
        return "\(raw: unit.keyword) \(extent)\(exclusion)"
    }
}
