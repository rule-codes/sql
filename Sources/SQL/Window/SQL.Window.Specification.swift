public import ISO_9075

extension SQL.Window {
    public struct Specification {
        let partitions: [ISO.`9075`.Fragment]
        let orderings: [ISO.`9075`.Fragment]
        let frame: SQL.Window.Frame?

        public init() {
            self.init(partitions: [], orderings: [], frame: nil)
        }

        init(partitions: [ISO.`9075`.Fragment], orderings: [ISO.`9075`.Fragment], frame: SQL.Window.Frame?) {
            self.partitions = partitions
            self.orderings = orderings
            self.frame = frame
        }
    }
}

extension SQL.Window.Specification: Sendable {}

extension SQL.Window.Specification {
    var queryFragment: ISO.`9075`.Fragment {
        ([
            partitions.isEmpty ? nil : "PARTITION BY \(partitions.joined(separator: ", "))",
            orderings.isEmpty ? nil : "ORDER BY \(orderings.joined(separator: ", "))",
            frame?.queryFragment,
        ] as [ISO.`9075`.Fragment?])
        .compactMap(\.self)
        .joined(separator: " ")
    }
}

extension SQL.Window.Specification {
    public func partition(by expression: some SQL.Query.Expression) -> Self {
        Self(partitions: partitions + [expression.queryFragment], orderings: orderings, frame: frame)
    }

    public func partition(
        @SQL.Query.Builder<()>
        by expressions: () -> [ISO.`9075`.Fragment]
    ) -> Self {
        Self(partitions: partitions + expressions(), orderings: orderings, frame: frame)
    }

    public func order(by expression: some SQL.Query.Expression) -> Self {
        Self(partitions: partitions, orderings: orderings + [expression.queryFragment], frame: frame)
    }

    public func order(
        @SQL.Query.Builder<()>
        by expressions: () -> [ISO.`9075`.Fragment]
    ) -> Self {
        Self(partitions: partitions, orderings: orderings + expressions(), frame: frame)
    }

    public func framed(_ frame: SQL.Window.Frame) -> Self {
        Self(partitions: partitions, orderings: orderings, frame: frame)
    }

    public func rows(
        between start: SQL.Window.Bound,
        and end: SQL.Window.Bound,
        excluding exclusion: SQL.Window.Exclusion? = nil
    ) -> Self {
        framed(SQL.Window.Frame(.rows, from: start, to: end, excluding: exclusion))
    }

    public func rows(
        _ start: SQL.Window.Bound,
        excluding exclusion: SQL.Window.Exclusion? = nil
    ) -> Self {
        framed(SQL.Window.Frame(.rows, from: start, excluding: exclusion))
    }

    public func range(
        between start: SQL.Window.Bound,
        and end: SQL.Window.Bound,
        excluding exclusion: SQL.Window.Exclusion? = nil
    ) -> Self {
        framed(SQL.Window.Frame(.range, from: start, to: end, excluding: exclusion))
    }

    public func range(
        _ start: SQL.Window.Bound,
        excluding exclusion: SQL.Window.Exclusion? = nil
    ) -> Self {
        framed(SQL.Window.Frame(.range, from: start, excluding: exclusion))
    }

    public func groups(
        between start: SQL.Window.Bound,
        and end: SQL.Window.Bound,
        excluding exclusion: SQL.Window.Exclusion? = nil
    ) -> Self {
        framed(SQL.Window.Frame(.groups, from: start, to: end, excluding: exclusion))
    }

    public func groups(
        _ start: SQL.Window.Bound,
        excluding exclusion: SQL.Window.Exclusion? = nil
    ) -> Self {
        framed(SQL.Window.Frame(.groups, from: start, excluding: exclusion))
    }
}
