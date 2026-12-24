internal import ISO_9075_2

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
    var fragment: ISO.`9075`.`2`.Fragment {
        let extent: ISO.`9075`.`2`.Fragment =
            switch end {
            case let end?: "BETWEEN \(start.fragment) AND \(end.fragment)"
            case nil: start.fragment
            }
        let exclusion: ISO.`9075`.`2`.Fragment = self.exclusion.map { " \(raw: $0.clause)" } ?? ""
        return "\(raw: unit.keyword) \(extent)\(exclusion)"
    }
}
