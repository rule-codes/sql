public import ISO_9075_2

extension SQL.Window {
    public struct Specification {
        let partitions: [ISO.`9075`.`2`.Fragment]
        let orderings: [ISO.`9075`.`2`.Fragment]
        let frame: SQL.Window.Frame?

        public init() {
            self.init(partitions: [], orderings: [], frame: nil)
        }

        init(partitions: [ISO.`9075`.`2`.Fragment], orderings: [ISO.`9075`.`2`.Fragment], frame: SQL.Window.Frame?) {
            self.partitions = partitions
            self.orderings = orderings
            self.frame = frame
        }
    }
}

extension SQL.Window.Specification: Sendable {}

extension SQL.Window.Specification {
    var fragment: ISO.`9075`.`2`.Fragment {
        var specification = ISO.`9075`.`2`.Fragment()
        if !partitions.isEmpty {
            specification.append(sql: "PARTITION BY ")
            specification.append(partitions, separator: ", ")
        }
        if !orderings.isEmpty {
            specification.append(sql: partitions.isEmpty ? "ORDER BY " : " ORDER BY ")
            specification.append(orderings, separator: ", ")
        }
        if let frame {
            if !specification.segments.isEmpty { specification.append(sql: " ") }
            specification.append(frame.fragment)
        }
        return specification
    }
}

extension SQL.Window.Specification {
    public func partition(by expression: some SQL.Query.Expression) -> Self {
        Self(partitions: partitions + [expression.fragment], orderings: orderings, frame: frame)
    }

    public func partition(
        @SQL.Query.Builder<()>
        by expressions: () -> [ISO.`9075`.`2`.Fragment]
    ) -> Self {
        Self(partitions: partitions + expressions(), orderings: orderings, frame: frame)
    }

    public func order(by expression: some SQL.Query.Expression<some _Orderable>) -> Self {
        Self(partitions: partitions, orderings: orderings + expression.orderings, frame: frame)
    }

    public func order(
        @SQL.Query.Builder<_OrderClause>
        by expressions: () -> [ISO.`9075`.`2`.Fragment]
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

extension SQL.Window.Specification: Swift.Equatable {}
extension SQL.Window.Specification: Swift.Hashable {}
